from pathlib import Path
import http.cookiejar
import json
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid

ROOT=Path(__file__).resolve().parents[1]
ACCOUNTS=json.JSONDecoder().raw_decode((ROOT.parent/'database_accounts.json').read_text(encoding='utf-8-sig').lstrip())[0]
BASE='http://127.0.0.1:8088'
checks=[]

class Client:
    def __init__(self):
        self.cookies=http.cookiejar.CookieJar()
        self.opener=urllib.request.build_opener(urllib.request.HTTPCookieProcessor(self.cookies))
        self.csrf=''
    def request(self,path,data=None,expected=200,csrf=True,headers=None):
        h=headers.copy() if headers else {}
        payload=None
        if data is not None:
            payload=urllib.parse.urlencode(data).encode()
            h['Content-Type']='application/x-www-form-urlencoded;charset=UTF-8'
            if csrf and self.csrf:h['X-CSRF-Token']=self.csrf
        request=urllib.request.Request(BASE+path,data=payload,headers=h)
        try:
            with self.opener.open(request,timeout=15) as r:status=r.status;body=r.read().decode('utf-8')
        except urllib.error.HTTPError as e:
            status=e.code;body=e.read().decode('utf-8')
        if status!=expected:raise AssertionError(f'{path}: expected {expected}, got {status}: {body}')
        try:return json.loads(body)
        except json.JSONDecodeError:return body
    def login(self,user):
        data=self.request('/api/login',{'username':user,'password':ACCOUNTS[user]})
        self.csrf=data['csrf'];return data

def check(name,condition=True):
    if not condition:raise AssertionError(name)
    checks.append(name);print('PASS:',name,flush=True)

def main():
    started=time.time()
    anon=Client()
    check('C++ health endpoint',anon.request('/api/health')['backend']=='C++17')
    check('HTML and frontend assets served','城市犯罪事件管理' in anon.request('/') and 'renderCases' in anon.request('/app.js'))
    anon.request('/api/cases',expected=401)
    anon.request('/api/login',{'username':'root','password':'not-used'},expected=401)
    anon.request('/api/login',{'username':'officer_demo','password':'incorrect-password'},expected=401)
    anon.request('/database_accounts.json',expected=404)
    check('anonymous access, wrong password, root login and secret-file access denied')
    clients={}
    for user in ACCOUNTS:
        client=Client();profile=client.login(user);clients[user]=client
        check('native MySQL login: '+user,profile['profile'][0]['user_name']==user)
    first=clients['officer_demo'];second=clients['officer_second_demo'];manager=clients['manager_demo'];tech=clients['technician_demo'];public=clients['public_demo']
    cases1=first.request('/api/cases');cases2=second.request('/api/cases');casesm=manager.request('/api/cases')
    ids1={r['case_id'] for r in cases1};ids2={r['case_id'] for r in cases2};idsm={r['case_id'] for r in casesm}
    check('officers see separate scopes; manager sees district officers',bool(ids1) and bool(ids2) and ids1.isdisjoint(ids2) and ids1<=idsm and idsm.isdisjoint(ids2))
    public.request('/api/cases',expected=403);public.request('/api/accounts',expected=403);public.request('/api/audit',expected=403);tech.request('/api/cases',expected=403)
    check('API permission checks block public and technician case access')
    stats=public.request('/api/statistics')
    check('public statistics contain no case/person details',bool(stats) and set(stats[0])=={'case_month','district_name','case_type','total_cases','closed_cases'})
    check('authorized person details',bool(first.request('/api/people?case_id='+cases1[0]['case_id'])))
    check('cross-district person query returns no rows',first.request('/api/people?case_id='+cases2[0]['case_id'])==[])
    first.request('/api/cases/update',{'case_id':cases2[0]['case_id'],'case_status':'filed'},expected=403)
    first.request('/api/cases/update',{'case_id':cases1[0]['case_id'],'case_status':'filed'},expected=403,csrf=False)
    first.request('/api/cases/update',{'case_id':'1 OR 1=1','case_status':'filed'},expected=400)
    first.request('/api/logout',{},expected=403,headers={'Origin':'http://malicious.invalid'})
    check('cross-district write, CSRF, SQL injection and foreign origin blocked')
    before=len(first.request('/api/cases'))
    marker='WEBTEST-'+uuid.uuid4().hex[:16]
    created=first.request('/api/cases/create',{'case_no':marker,'case_type':"测试'类型",'case_time':'2026-11-01T08:00','file_time':'2026-11-01T09:00','district_id':cases1[0]['district_id'],'address':'虚构集成测试地点','case_desc':"引号'与<script>文本"})['result'][0]['case_id']
    try:
        new=next(r for r in first.request('/api/cases') if r['case_id']==created)
        check('prepared statements preserve quotes and text',new['case_type']=="测试'类型" and new['case_desc']=="引号'与<script>文本")
        first.request('/api/cases/update',{'case_id':created,'case_status':'closed','close_time':'','case_desc':'invalid'},expected=400)
        first.request('/api/cases/update',{'case_id':created,'case_status':'investigating','close_time':'','case_desc':'验证办理'})
        check('invalid closing rejected; open case remains editable',next(r for r in first.request('/api/cases') if r['case_id']==created)['case_status']=='investigating')
        manager.request('/api/cases/delete',{'case_id':created},expected=400)
        first.request('/api/cases/update',{'case_id':created,'case_status':'filed','close_time':'','case_desc':'准备清理'})
        manager_police=next(r['lead_police_id'] for r in casesm if r['police_name']=='演示管理人员')
        manager.request('/api/cases/assign',{'case_id':created,'police_id':manager_police})
        check('manager assignment changes officer visibility',not any(r['case_id']==created for r in first.request('/api/cases')))
    finally:
        manager.request('/api/cases/delete',{'case_id':created})
    check('temporary case removed; original row count restored',len(first.request('/api/cases'))==before)
    archived=next(r for r in cases1 if r['case_status']=='closed')
    manager_police=next(r['lead_police_id'] for r in casesm if r['police_name']=='演示管理人员')
    first.request('/api/cases/update',{'case_id':archived['case_id'],'case_status':'investigating','close_time':'','case_desc':'尝试重开'},expected=409)
    manager.request('/api/cases/assign',{'case_id':archived['case_id'],'police_id':manager_police},expected=409)
    check('closed cases reject updates and assignment through API')
    report=manager.request('/api/reports/create',{'start_time':'2026-09-01','end_time':'2026-12-01','case_type':''})['request_id']
    entry=next(r for r in manager.request('/api/reports') if r['request_id']==report)
    check('report transaction and scoped statistics',entry['request_status']=='completed' and json.loads(entry['content'])['total_cases']==len(casesm))
    manager.request('/api/reports/generate',{'request_id':report},expected=400)
    check('duplicate report generation rejected')
    accounts=tech.request('/api/accounts');target=next(r for r in accounts if r['user_name']=='officer_second_demo');oldstatus=target['account_status']
    try:
        tech.request('/api/accounts/status',{'user_id':target['user_id'],'account_status':'disable'})
        second.request('/api/cases',expected=401)
        Client().request('/api/login',{'username':'officer_second_demo','password':ACCOUNTS['officer_second_demo']},expected=403)
        check('disabled account invalidates existing HTTP session and blocks new login')
    finally:
        tech.request('/api/accounts/status',{'user_id':target['user_id'],'account_status':oldstatus})
    second.login('officer_second_demo')
    check('reactivated account logs in again',len(second.request('/api/cases'))==len(cases2))
    had_public='public' in (target['roles'] or '').split(',')
    if not had_public:
        try:
            tech.request('/api/accounts/role',{'user_id':target['user_id'],'role_code':'public','action':'assign'})
            check('role assignment endpoint',any(r['role_code']=='public' for r in second.request('/api/profile')['profile']))
        finally:
            tech.request('/api/accounts/role',{'user_id':target['user_id'],'role_code':'public','action':'revoke'})
    logs=tech.request('/api/audit')
    check('automatic audit contains browser-backend operations',any(r['target_table']=='crime_case' for r in logs) and any(r['user_name']=='technician_demo' for r in logs))
    manager.request('/api/accounts',expected=403)
    public.request('/api/reports/create',{'start_time':'2026-09-01','end_time':'2026-12-01'},expected=403)
    check('manager cannot manage accounts; public cannot generate reports')
    for client in clients.values():client.request('/api/logout',{})
    first.request('/api/cases',expected=401)
    check('logout clears server-side authorization')
    report={'passed':len(checks),'checks':checks,'seconds':round(time.time()-started,2),'case_counts':{'officer':len(cases1),'second_officer':len(cases2),'manager':len(casesm)},'notes':'Temporary case deleted; original account status/roles restored. One test report and committed audit records retained.'}
    (ROOT/'test-results.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
    print('All integration checks passed:',len(checks),flush=True)

if __name__=='__main__':main()
