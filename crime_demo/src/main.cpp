#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <winsock2.h>
#include <ws2tcpip.h>
#include <windows.h>
#include <bcrypt.h>
#include <wincrypt.h>
#pragma comment(lib, "Crypt32.lib")
#include <mysql.h>
#include <algorithm>
#include <atomic>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <set>
#include <sstream>
#include <stdexcept>
#include <string>
#include <thread>
#include <vector>

using Fields=std::map<std::string,std::string>;
using Row=std::map<std::string,std::optional<std::string>>;
using Rows=std::vector<Row>;
using Param=std::optional<std::string>;
using Clock=std::chrono::steady_clock;
struct Error:std::runtime_error {int status; Error(int s,const std::string&m):runtime_error(m),status(s){}};

std::string quote(const std::string&s){
    std::string out="\"";
    for(unsigned char c:s){switch(c){case '"':out+="\\\"";break;case '\\':out+="\\\\";break;case '\n':out+="\\n";break;case '\r':out+="\\r";break;case '\t':out+="\\t";break;default:if(c<32){const char*h="0123456789abcdef";out+="\\u00";out+=h[c>>4];out+=h[c&15];}else out+=char(c);}}
    return out+'"';
}
std::string json(const Rows&rows){
    std::string out="[";bool first=true;
    for(const auto&r:rows){if(!first)out+=',';first=false;out+='{';bool field=true;for(const auto&kv:r){if(!field)out+=',';field=false;out+=quote(kv.first)+":"+(kv.second?quote(*kv.second):"null");}out+='}';}
    return out+"]";
}
std::string value(const Row&r,const std::string&key){auto i=r.find(key);return i==r.end()||!i->second?"":*i->second;}
std::string hexToken(){unsigned char data[32];if(BCryptGenRandom(nullptr,data,sizeof data,BCRYPT_USE_SYSTEM_PREFERRED_RNG)!=0)throw Error(500,"无法生成会话凭证");std::string s;const char*h="0123456789abcdef";for(auto c:data){s+=h[c>>4];s+=h[c&15];}return s;}

class Database{
    MYSQL* db=nullptr;
public:
    Database(const std::string&user,const std::string&password){
        db=mysql_init(nullptr);if(!db)throw Error(500,"无法初始化数据库连接");
        unsigned int timeout=5;mysql_options(db,MYSQL_OPT_CONNECT_TIMEOUT,&timeout);
        timeout=90;mysql_options(db,MYSQL_OPT_READ_TIMEOUT,&timeout);mysql_options(db,MYSQL_OPT_WRITE_TIMEOUT,&timeout);
        const char*charset="utf8mb4";mysql_options(db,MYSQL_SET_CHARSET_NAME,charset);
        if(!mysql_real_connect(db,"127.0.0.1",user.c_str(),password.c_str(),"crime_management",3306,nullptr,CLIENT_MULTI_RESULTS)){
            mysql_close(db);db=nullptr;throw Error(401,"数据库登录失败，请检查账号、密码及 MySQL 服务");
        }
    }
    ~Database(){if(db)mysql_close(db);}
    Database(const Database&)=delete;Database&operator=(const Database&)=delete;
    Rows select(const std::string&q){
        if(mysql_real_query(db,q.data(),static_cast<unsigned long>(q.size())))throw Error(400,mysql_error(db));
        MYSQL_RES*res=mysql_store_result(db);Rows rows;
        if(res){unsigned n=mysql_num_fields(res);MYSQL_FIELD*fields=mysql_fetch_fields(res);MYSQL_ROW row;
            while((row=mysql_fetch_row(res))){unsigned long*l=mysql_fetch_lengths(res);Row r;for(unsigned i=0;i<n;i++)r[fields[i].name]=row[i]?Param(std::string(row[i],l[i])):std::nullopt;rows.push_back(std::move(r));}mysql_free_result(res);
        }else if(mysql_field_count(db))throw Error(500,mysql_error(db));
        int next;while((next=mysql_next_result(db))==0){auto*r=mysql_store_result(db);if(r)mysql_free_result(r);}if(next>0)throw Error(400,mysql_error(db));return rows;
    }
    void call(const std::string&q,const std::vector<Param>&params){
        MYSQL_STMT*raw=mysql_stmt_init(db);if(!raw)throw Error(500,"无法创建数据库语句");
        std::unique_ptr<MYSQL_STMT,decltype(&mysql_stmt_close)>stmt(raw,mysql_stmt_close);
        if(mysql_stmt_prepare(raw,q.c_str(),static_cast<unsigned long>(q.size())))throw Error(400,mysql_stmt_error(raw));
        if(mysql_stmt_param_count(raw)!=params.size())throw Error(500,"数据库参数数量错误");
        std::vector<MYSQL_BIND>binds(params.size());std::vector<unsigned long>lengths(params.size());
        for(size_t i=0;i<params.size();i++){binds[i]={};if(!params[i])binds[i].buffer_type=MYSQL_TYPE_NULL;else{lengths[i]=static_cast<unsigned long>(params[i]->size());binds[i].buffer_type=MYSQL_TYPE_STRING;binds[i].buffer=const_cast<char*>(params[i]->data());binds[i].buffer_length=lengths[i];binds[i].length=&lengths[i];}}
        if(!binds.empty()&&mysql_stmt_bind_param(raw,binds.data()))throw Error(400,mysql_stmt_error(raw));
        if(mysql_stmt_execute(raw))throw Error(400,mysql_stmt_error(raw));
        int status;do{if(mysql_stmt_store_result(raw))throw Error(400,mysql_stmt_error(raw));mysql_stmt_free_result(raw);status=mysql_stmt_next_result(raw);}while(status==0);
        if(status>0)throw Error(400,mysql_stmt_error(raw));
    }
};

struct Session{
    std::string token,csrf,user;std::unique_ptr<Database>db;std::mutex mutex;Clock::time_point used=Clock::now();
};
std::mutex sessionsMutex;std::map<std::string,std::shared_ptr<Session>>sessions;
std::mutex attemptsMutex;struct Attempt{int count=0;Clock::time_point since=Clock::now();};std::map<std::string,Attempt>attempts;
int port=8088;std::filesystem::path webRoot;

std::string lower(std::string s){for(char&c:s)c=static_cast<char>(std::tolower(static_cast<unsigned char>(c)));return s;}
std::string trim(std::string s){auto l=s.find_first_not_of(" \t");if(l==std::string::npos)return {};return s.substr(l,s.find_last_not_of(" \t")-l+1);}
std::string decode(const std::string&s){std::string o;for(size_t i=0;i<s.size();i++){if(s[i]=='+')o+=' ';else if(s[i]=='%'){if(i+2>=s.size())throw Error(400,"无效的请求编码");auto digit=[](char c){if(c>='0'&&c<='9')return c-'0';c=char(std::tolower(static_cast<unsigned char>(c)));if(c>='a'&&c<='f')return c-'a'+10;return -1;};int a=digit(s[i+1]),b=digit(s[i+2]);if(a<0||b<0)throw Error(400,"无效的请求编码");char c=char(a*16+b);if(c=='\0')throw Error(400,"请求包含空字符");o+=c;i+=2;}else o+=s[i];}return o;}
Fields parseForm(const std::string&s){Fields out;std::istringstream in(s);std::string part;while(std::getline(in,part,'&')){if(part.empty())continue;auto p=part.find('=');auto k=decode(part.substr(0,p));auto v=p==std::string::npos?"":decode(part.substr(p+1));if(!out.emplace(k,v).second)throw Error(400,"请求参数重复");}return out;}
std::string field(const Fields&f,const std::string&k,size_t max=1000,bool required=true){auto i=f.find(k);std::string s=i==f.end()?"":i->second;if((required&&s.empty())||s.size()>max)throw Error(400,"字段缺失或过长："+k);return s;}
std::string integer(const Fields&f,const std::string&k,bool required=true){auto s=field(f,k,10,required);if(s.empty())return s;if(!std::all_of(s.begin(),s.end(),[](unsigned char c){return c>='0'&&c<='9';})||std::stoull(s)>4294967295ULL||s=="0")throw Error(400,"无效编号："+k);return s;}
Param optional(std::string s){return s.empty()?std::nullopt:Param(std::move(s));}
std::string date(const Fields&f,const std::string&k,bool required=true){auto s=field(f,k,19,required);std::replace(s.begin(),s.end(),'T',' ');if(s.size()==16)s+=":00";if(!s.empty()&&s.size()!=10&&s.size()!=19)throw Error(400,"日期格式错误："+k);return s;}
struct Request{std::string method,path,body;Fields headers,query;};
struct Response{int status=200;std::string body,type="application/json; charset=utf-8",cookie;};
Request readRequest(SOCKET fd){
    std::string bytes;char buf[4096];size_t end;
    while((end=bytes.find("\r\n\r\n"))==std::string::npos){int n=recv(fd,buf,sizeof buf,0);if(n<=0)throw Error(400,"请求不完整");bytes.append(buf,n);if(bytes.size()>65536)throw Error(413,"请求过大");}
    if(end>16384)throw Error(413,"请求头过大");
    std::istringstream headers(bytes.substr(0,end));Request r;std::string line,url,version;std::getline(headers,line);std::istringstream first(line);first>>r.method>>url>>version;
    if(version!="HTTP/1.1"||url.size()>2048)throw Error(400,"无效的HTTP请求");
    auto q=url.find('?');r.path=url.substr(0,q);if(q!=std::string::npos)r.query=parseForm(url.substr(q+1));
    while(std::getline(headers,line)){if(!line.empty()&&line.back()=='\r')line.pop_back();auto p=line.find(':');if(p==std::string::npos)throw Error(400,"无效请求头");auto k=lower(trim(line.substr(0,p)));if(!r.headers.emplace(k,trim(line.substr(p+1))).second)throw Error(400,"重复请求头");}
    const auto host=r.headers["host"];
    if(host!="127.0.0.1:"+std::to_string(port)&&host!="localhost:"+std::to_string(port))throw Error(403,"请通过本机地址访问");
    if(r.headers.count("origin")&&r.headers["origin"]!="http://"+host)throw Error(403,"拒绝跨站请求");
    if(r.headers.count("transfer-encoding"))throw Error(400,"不支持分块请求");
    size_t len=0;if(r.headers.count("content-length")){const auto&s=r.headers["content-length"];if(s.empty()||s.size()>6||!std::all_of(s.begin(),s.end(),[](unsigned char c){return c>='0'&&c<='9';}))throw Error(400,"无效内容长度");len=std::stoul(s);}
    if(len>32768)throw Error(413,"请求内容过大");
    r.body=bytes.substr(end+4);while(r.body.size()<len){int n=recv(fd,buf,static_cast<int>(std::min(sizeof buf,len-r.body.size())),0);if(n<=0)throw Error(400,"请求内容不完整");r.body.append(buf,n);}r.body.resize(len);
    if(r.method!="GET"&&r.method!="POST")throw Error(405,"不支持的请求方法");
    if(r.method=="POST"&&r.headers["content-type"].find("application/x-www-form-urlencoded")!=0)throw Error(415,"请求格式必须为表单编码");
    return r;
}
// Failed sign-ins may have no database connection.
std::mutex auditMutex;
bool auditWriteFailed[2]={};
const wchar_t* auditFile(bool activity){
    return activity?L"staff-activity.log":L"auth-audit.log";
}
void writeAudit(const std::string& user,const char* event,const char* result,bool activity=false){
    std::lock_guard<std::mutex> lock(auditMutex);
    SYSTEMTIME t;GetLocalTime(&t);
    char stamp[40];
    sprintf_s(stamp,"%04d-%02d-%02d %02d:%02d:%02d",t.wYear,t.wMonth,t.wDay,t.wHour,t.wMinute,t.wSecond);
    std::ofstream out(webRoot.parent_path()/auditFile(activity),std::ios::binary|std::ios::app);
    out<<stamp<<'\t'<<user<<'\t'<<event<<'\t'<<result<<'\n';
    out.flush();
    if(!out){auditWriteFailed[activity]=true;std::cerr<<"审计日志写入失败\n";}
}
Rows auditHistory(bool activity){
    std::lock_guard<std::mutex> lock(auditMutex);
    if(auditWriteFailed[activity])throw Error(500,"审计日志写入异常，请检查目录权限和磁盘空间");
    std::ifstream in(webRoot.parent_path()/auditFile(activity),std::ios::binary|std::ios::ate);
    if(!in){
        if(!std::filesystem::exists(webRoot.parent_path()/auditFile(activity)))return {};
        throw Error(500,"无法读取审计日志");
    }
    std::string line;
    if(in.tellg()>std::streamoff(256000)){
        in.seekg(-256000,std::ios::end);
        std::getline(in,line);
    }else in.seekg(0);
    Rows rows;
    while(std::getline(in,line)){
        std::istringstream fields(line);
        std::string stamp,user,event,result;
        if(std::getline(fields,stamp,'\t')&&std::getline(fields,user,'\t')&&
           std::getline(fields,event,'\t')&&std::getline(fields,result))
            rows.push_back({{"operated_at",stamp},{"user_name",user},{"operation_type",event},{"operation_desc",result}});
    }
    std::reverse(rows.begin(),rows.end());
    if(rows.size()>1000)rows.resize(1000);
    return rows;
}
void expireSessions(){
    std::lock_guard<std::mutex> lock(sessionsMutex);
    for(auto i=sessions.begin();i!=sessions.end();){
        if(Clock::now()-i->second->used>std::chrono::minutes(30)){
            writeAudit(i->second->user,"会话过期","连续 30 分钟无操作");
            i=sessions.erase(i);
        }else ++i;
    }
}
std::string sessionToken(const Request&r){
    std::string token;auto h=r.headers.find("cookie");if(h!=r.headers.end()){std::istringstream in(h->second);std::string part;while(std::getline(in,part,';')){part=trim(part);if(part.rfind("crime_session=",0)==0)token=part.substr(14);}}
    return token;
}
std::shared_ptr<Session>getSession(const std::string& token){
    std::lock_guard<std::mutex>lock(sessionsMutex);auto i=sessions.find(token);if(i==sessions.end())throw Error(401,"请先登录");
    if(Clock::now()-i->second->used>std::chrono::minutes(30)){writeAudit(i->second->user,"会话过期","连续 30 分钟无操作");sessions.erase(i);throw Error(401,"登录已过期，请重新登录");}i->second->used=Clock::now();return i->second;
}
Rows profile(Database&db){return db.select("SELECT DISTINCT user_id,user_name,account_status,role_code,permission_code FROM v_user_permissions WHERE user_name=SUBSTRING_INDEX(USER(),'@',1) ORDER BY role_code,permission_code");}
bool has(const Rows&p,const std::string&permission){return std::any_of(p.begin(),p.end(),[&](const Row&r){return value(r,"permission_code")==permission;});}
void require(const Rows&p,const std::string&permission){if(!has(p,permission))throw Error(403,"当前身份没有此操作权限");}
void requireEditableCase(Database&db,const std::string&id){
    auto rows=db.select("SELECT case_status FROM v_region_cases WHERE case_id="+id);
    if(rows.empty())throw Error(403,"无权访问该案件");
    if(value(rows[0],"case_status")=="closed")throw Error(409,"案件已结案，仅允许查看，不能修改或重新分派");
}

// Only record fixed action names. Never persist request parameters or response bodies.
const char* staffAction(const Request& r){
    static const std::map<std::string,const char*> queries={
        {"/api/cases","查询案件列表"},{"/api/case-detail","查看案件详情"},
        {"/api/people","查询关联人员"},{"/api/source-cases","查询多源案件"},
        {"/api/reports","查询历史报告"},{"/api/category-events","查询分类案件"},
        {"/api/accounts","查询账号列表"},{"/api/audit","查阅审计日志"},
        {"/api/categories","查询犯罪分类"},{"/api/staff/categories","查询犯罪类型明细"},
        {"/api/staff/month-groups","查询月度明细"},{"/api/statistics","查询案件统计"},
        {"/api/statistics/victims","查询受害人统计"},{"/api/statistics/status","查询案件状态统计"},
        {"/api/statistics/districts","查询辖区统计"},{"/api/statistics/month-groups","查询月度汇总"},
        {"/api/statistics/overview","查询统计总览"},{"/api/statistics/yearly","查询年度统计"},
        {"/api/statistics/types","查询类型统计"},{"/api/statistics/sources","查询来源统计"},
        {"/api/statistics/details","查询统计明细"}
    };
    static const std::map<std::string,const char*> changes={
        {"/api/reports/create","创建报告"},{"/api/reports/generate","重新生成报告"},
        {"/api/reports/remove","移除历史报告"},{"/api/cases/create","新增案件"},
        {"/api/cases/update","修改案件"},{"/api/cases/delete","删除案件"},
        {"/api/duty","分配办案辖区"},{"/api/accounts/status","变更账号状态"},
        {"/api/accounts/role","调整账号角色"},{"/api/accounts/create","开通工作人员账号"}
    };
    const auto& actions=r.method=="GET"?queries:changes;
    auto it=actions.find(r.path);
    return it==actions.end()?nullptr:it->second;
}

Response handle(const Request&r){
    if(r.method=="GET"&&(r.path=="/"||r.path=="/app.js"||r.path=="/style.css"||r.path=="/multi-source.html")){
        auto name=r.path=="/"?"index.html":r.path.substr(1);std::ifstream f(webRoot/name,std::ios::binary);if(!f)throw Error(404,"页面文件不存在");std::string body((std::istreambuf_iterator<char>(f)),{});
        return {200,body,r.path=="/"||r.path=="/multi-source.html"?"text/html; charset=utf-8":(r.path=="/app.js"?"text/javascript; charset=utf-8":"text/css; charset=utf-8")};
    }
    if(r.method=="GET"&&r.path=="/api/health")return {200,"{\"ok\":true,\"backend\":\"C++17\"}"};
    if(r.method=="POST"&&r.path=="/api/login"){
        std::string actor="未知账号";
        try{
        auto f=parseForm(r.body);
        auto user=field(f,"username",32);
        if(user=="officer_demo"||user=="officer_second_demo"||user=="manager_demo"||user=="technician_demo")actor=user;
        auto password=field(f,"password",255);
        if(user=="public_demo"||user=="root"||!std::all_of(user.begin(),user.end(),[](unsigned char c){return std::isalnum(c)||c=='_';}))throw Error(401,"请使用工作人员账号登录");
        if(user.rfind("staff_",0)==0)actor=user;
        {std::lock_guard<std::mutex>lock(attemptsMutex);auto&a=attempts[user];if(Clock::now()-a.since>std::chrono::minutes(1))a=Attempt{};if(a.count>=8)throw Error(429,"尝试次数过多，请一分钟后重试");a.count++;}
        auto s=std::make_shared<Session>();s->user=user;s->db=std::make_unique<Database>(user,password);auto p=profile(*s->db);
        if(p.empty()||value(p[0],"account_status")!="active")throw Error(403,"该业务账号已停用或未配置权限");
        s->token=hexToken();s->csrf=hexToken();
        expireSessions();
        {std::lock_guard<std::mutex>lock(sessionsMutex);if(sessions.size()>=64)throw Error(503,"当前会话较多，请稍后重试");sessions.emplace(s->token,s);}
        {std::lock_guard<std::mutex>lock(attemptsMutex);attempts.erase(user);}
        writeAudit(user,"登录成功","已建立会话");
        return {200,"{\"profile\":"+json(p)+",\"csrf\":"+quote(s->csrf)+"}","application/json; charset=utf-8","crime_session="+s->token+"; HttpOnly; SameSite=Strict; Path=/"};
        }catch(const Error& e){
            writeAudit(actor,e.status==429?"登录受限":"登录失败",
                e.status==429?"一分钟内尝试次数过多":e.status==403?"账号停用或未授权":
                e.status==401?"身份验证失败或数据库不可用":e.status==400?"登录信息格式错误":"服务异常");
            throw;
        }
    }
    if(r.path.rfind("/api/",0)!=0)throw Error(404,"页面不存在");
    static const std::set<std::string> publicPaths={
        "/api/statistics","/api/statistics/victims","/api/statistics/status","/api/statistics/districts",
        "/api/statistics/month-groups","/api/statistics/overview","/api/statistics/sources",
        "/api/statistics/yearly","/api/categories"};
    const bool aggregate=r.method=="GET" && publicPaths.count(r.path);
    std::shared_ptr<Session> s;
    const auto token=sessionToken(r);
    const bool guest=aggregate&&token.empty();
    if(guest){
        std::ifstream config(webRoot.parent_path()/L"public.db",std::ios::binary);
        std::string blob((std::istreambuf_iterator<char>(config)),{});
        DATA_BLOB input{static_cast<DWORD>(blob.size()),reinterpret_cast<BYTE*>(blob.data())},output{};
        if(blob.empty()||!CryptUnprotectData(&input,nullptr,nullptr,nullptr,nullptr,CRYPTPROTECT_UI_FORBIDDEN,&output))
            throw Error(503,"公开统计连接未配置");
        std::string pw(reinterpret_cast<char*>(output.pbData),output.cbData);
        SecureZeroMemory(output.pbData,output.cbData);LocalFree(output.pbData);
        s=std::make_shared<Session>();
        s->db=std::make_unique<Database>("public_demo",pw);
    }else s=getSession(token);
    std::lock_guard<std::mutex>lock(s->mutex);auto p=profile(*s->db);
    if(p.empty()||value(p[0],"account_status")!="active"){
        if(guest)throw Error(403,"公众访问已停用。工作人员请登录后查看。");
        std::lock_guard<std::mutex>guard(sessionsMutex);if(sessions.erase(s->token))writeAudit(s->user,"会话失效","账号已停用或权限已撤销");
        throw Error(401,"业务账号已停用，请重新登录");
    }
    const auto action=guest?nullptr:staffAction(r);
    const auto started=Clock::now();
    auto logResult=[&](int status){
        if(!action)return;
        // Only successful sidebar reads are optional. Detail, write and failure events stay audited.
        static const std::set<std::string> initialReads={
            "/api/cases","/api/source-cases","/api/reports","/api/accounts","/api/audit",
            "/api/categories","/api/staff/categories","/api/staff/month-groups",
            "/api/statistics","/api/statistics/districts","/api/statistics/status",
            "/api/statistics/month-groups","/api/statistics/victims"
        };
        auto nav=r.headers.find("x-page-load");
        if(status==200&&r.method=="GET"&&nav!=r.headers.end()&&nav->second=="sidebar"&&initialReads.count(r.path)){
            bool initial=true;
            for(const auto& [key,val]:r.query){
                if(val.empty()||((key=="page"&&val=="1")||key=="month"||key=="kind"))continue;
                initial=false;
            }
            if(initial)return;
        }
        auto ms=std::chrono::duration_cast<std::chrono::milliseconds>(Clock::now()-started).count();
        std::string result=status<400?"成功":status==403?"拒绝":"失败";
        result+=" · HTTP "+std::to_string(status)+" · "+std::to_string(ms)+" ms";
        writeAudit(s->user,action,result.c_str(),true);
    };
    auto dispatch=[&]()->Response{
    if(r.method=="POST"){
        auto i=r.headers.find("x-csrf-token");if(i==r.headers.end()||i->second!=s->csrf)throw Error(403,"操作凭证无效，请刷新页面");
    }
    if(has(p,"account.manage")&&!aggregate&&r.path!="/api/profile"&&r.path!="/api/logout"&&r.path!="/api/audit"&&r.path!="/api/accounts"&&r.path!="/api/accounts/status"&&r.path!="/api/accounts/role"&&r.path!="/api/accounts/create")
        throw Error(403,"技术人员仅可使用维护功能");
    auto&db=*s->db;
    if(r.method=="GET"){
        if(r.path=="/api/profile")return {200,"{\"profile\":"+json(p)+",\"csrf\":"+quote(s->csrf)+"}"};
        if(r.path=="/api/duty/options"){
            require(p,"case.manage_district");
            return {200,json(db.select("SELECT * FROM v_duty_options ORDER BY user_id"))};
        }
        if(r.path=="/api/duty"){
            require(p,"case.read");
            return {200,json(db.select("SELECT * FROM v_area_duty ORDER BY region_code,user_id"))};
        }
        if(r.path=="/api/district-options"){
            require(p,"case.write");
            return {200,json(db.select("SELECT district_id,district_name,region_code FROM v_authorized_district WHERE region_code IN ('LAPD','LASD') ORDER BY region_code,district_name"))};
        }
        if(r.path=="/api/cases"){
            require(p,"case.read");
            auto page=integer(r.query,"page",false),q=field(r.query,"q",240,false);
            auto status=field(r.query,"status",20,false),region=field(r.query,"region",5,false);
            auto offset=std::to_string((page.empty()?0:std::stoull(page)-1)*50);
            std::string where=" WHERE 1=1";
            if(!status.empty()){
                if(status!="filed"&&status!="closed"&&status!="investigating")throw Error(400,"状态无效");
                where+=" AND case_status='"+status+"'";
            }
            if(!region.empty()){
                if(region!="LAPD"&&region!="LASD")throw Error(400,"区域无效");
                where+=" AND region_code='"+region+"'";
            }
            if(!q.empty()){
                const char* hex="0123456789abcdef";
                std::string bytes;
                for(unsigned char x:q){bytes+=hex[x>>4];bytes+=hex[x&15];}
                auto term="CONVERT(0x"+bytes+" USING utf8mb4) COLLATE utf8mb4_0900_ai_ci";
                auto mode=field(r.query,"mode",10,false);
                if(mode=="number")where+=" AND case_no IN ("+term+",CONCAT('LAPD:',"+term+"),CONCAT('LASD:',"+term+"))";
                else where+=" AND (LOCATE("+term+",case_no)>0 OR LOCATE("+term+",case_type)>0 OR LOCATE("+term+",address)>0 OR LOCATE("+term+",district_name)>0)";
            }
            auto ids=db.select("SELECT case_id FROM v_region_cases"+where+" ORDER BY case_time DESC,case_id DESC LIMIT 51 OFFSET "+offset);
            if(ids.empty())return {200,"[]"};
            std::string list;
            for(auto& row:ids){if(!list.empty())list+=",";list+=value(row,"case_id");}
            return {200,json(db.select("SELECT * FROM v_region_detail WHERE case_id IN ("+list+") ORDER BY case_time DESC,case_id DESC"))};
        }
        if(r.path=="/api/people"){require(p,"case.read");auto id=integer(r.query,"case_id");return {200,json(db.select("SELECT case_id,person_id,person_name,birth_date,involvement_role,phone FROM v_case_person_details WHERE case_id="+id+" ORDER BY person_id"))};}
        if(r.path=="/api/case-detail"){
            require(p,"case.read");
            auto id=integer(r.query,"case_id");
            auto rows=db.select("SELECT d.*,v.case_id victim_record,v.age victim_age,v.sex victim_sex,v.descent victim_descent FROM v_region_detail d LEFT JOIN v_victim_detail v ON v.case_id=d.case_id WHERE d.case_id="+id+" LIMIT 1");
            if(rows.empty())throw Error(404,"案件不存在或已不在你的办理范围内，请刷新列表");
            return {200,json(rows)};
        }
        if(r.path=="/api/case-counts"){
            require(p,"case.read");
            return {200,json(db.select("SELECT COALESCE(SUM(total),0) total,COALESCE(SUM(areas),0) areas,COALESCE(SUM(closed),0) closed,(SELECT COUNT(*) FROM v_region_cases WHERE case_status='investigating') active,(SELECT GROUP_CONCAT(DISTINCT region_code ORDER BY region_code) FROM v_authorized_district WHERE region_code IN ('LAPD','LASD')) regions FROM v_region_summary"))};
        }
        if(r.path=="/api/statistics/victims"){
            require(p,"public.read");
            return {200,json(db.select("SELECT area,category_name,age_band,sex_group,n FROM v_victim_summary"))};
        }
        if(r.path=="/api/statistics/status"){
            require(p,"public.read");
            return {200,json(db.select("SELECT * FROM v_status_counts ORDER BY source_code,case_year,source_status_code"))};
        }
        if(r.path=="/api/statistics"){
            require(p,"public.read");
            return {200,json(db.select("SELECT case_month,source_code,total_cases,closed_cases FROM v_stat_monthly ORDER BY case_month DESC,source_code"))};
        }
        if(r.path=="/api/statistics/districts"){
            require(p,"public.read");
            return {200,json(db.select("SELECT district_id,district_name,total_cases FROM v_stat_district ORDER BY total_cases DESC,district_id"))};
        }
        if(r.path=="/api/statistics/overview"){
            require(p,"public.read");
            return {200,json(db.select("SELECT total_cases,closed_cases FROM v_stat_overview"))};
        }
        if(r.path=="/api/statistics/sources"){
            require(p,"public.read");
            return {200,json(db.select("SELECT source_code,total_cases,closed_cases FROM v_stat_source ORDER BY source_code"))};
        }
        if(r.path=="/api/statistics/yearly"){
            require(p,"public.read");
            return {200,json(db.select("SELECT case_year,source_code,total_cases,closed_cases FROM v_stat_yearly ORDER BY case_year DESC,source_code"))};
        }
        if(r.path=="/api/statistics/types"){
            require(p,"case.read");
            return {200,json(db.select("SELECT case_type,total_cases,closed_cases FROM v_stat_crime_type ORDER BY total_cases DESC,case_type"))};
        }
        if(r.path=="/api/statistics/month-groups"||r.path=="/api/staff/month-groups"){
            require(p,"public.read");
            auto m=field(r.query,"month",7);
            if(m.size()!=7||m[4]!='-'||m.substr(0,4).find_first_not_of("0123456789")!=std::string::npos||
               m.substr(5).find_first_not_of("0123456789")!=std::string::npos||m.substr(5)<"01"||m.substr(5)>"12")
                throw Error(400,"月份无效");
            if(aggregate)return {200,json(db.select("SELECT case_month,source_code,area_name,category_code,category_name,SUM(total_cases) total_cases,SUM(closed_cases) closed_cases FROM v_public_month_groups WHERE case_month='"+m+"' GROUP BY case_month,source_code,area_name,category_code,category_name"))};
            require(p,"case.read");
            return {200,json(db.select("SELECT * FROM v_public_month_groups WHERE case_month='"+m+"'"))};
        }
        if(r.path=="/api/statistics/details"){
            require(p,"case.read");
            auto m=field(r.query,"month",7);
            if(m.size()!=7||m[4]!='-'||m.find_first_not_of("0123456789-")!=std::string::npos)throw Error(400,"月份无效");
            auto offset=std::to_string((std::stoull(integer(r.query,"page"))-1)*50);
            return {200,json(db.select("SELECT case_month,source_code,district_name,case_type,total_cases,closed_cases FROM v_web_district_counts WHERE case_month='"+m+"' ORDER BY source_code,district_id,case_type LIMIT 51 OFFSET "+offset))};
        }
        if(r.path=="/api/reports"){require(p,"analysis.run");return {200,json(db.select("SELECT request_id,start_time,end_time,district_id,case_type,request_status,report_title,content,created_at FROM v_my_reports ORDER BY request_id DESC LIMIT 100"))};}
        if(r.path=="/api/accounts"){require(p,"account.manage");return {200,json(db.select("SELECT user_id,user_name,account_status,GROUP_CONCAT(DISTINCT role_code ORDER BY role_code SEPARATOR ',') AS roles FROM v_user_permissions GROUP BY user_id,user_name,account_status ORDER BY user_id"))};}
        if(r.path=="/api/audit"){require(p,"audit.read");
            auto kind=field(r.query,"kind",12,false);
            if(kind=="auth"||kind=="activity")return {200,json(auditHistory(kind=="activity"))};
            return {200,json(db.select("SELECT log_id,user_name,operation_type,target_table,target_id,operation_desc,operated_at FROM v_audit_log ORDER BY log_id DESC LIMIT 100"))};}
        if(r.path=="/api/categories"){
            require(p,"public.read");
            return {200,json(db.select("SELECT source_code,case_year,nature,category_code,category_name,SUM(total_cases) total_cases FROM v_category_stats GROUP BY source_code,case_year,nature,category_code,category_name"))};
        }
        if(r.path=="/api/staff/categories"){
            require(p,"case.read");
            require(p,"public.read");
            return {200,json(db.select("SELECT * FROM v_category_stats ORDER BY category_code,mapping_id,case_year"))};
        }
        if(r.path=="/api/category-events"){
            require(p,"source.read");
            auto id=integer(r.query,"mapping"),year=integer(r.query,"year",false);
            std::string filter=" WHERE mapping_id="+id;
            if(!year.empty()){
                auto y=std::stoull(year);
                if(y<2020||y>2024)throw Error(400,"年份无效");
                filter+=" AND event_at>='"+std::to_string(y)+"-01-01' AND event_at<'"+std::to_string(y+1)+"-01-01'";
            }
            auto offset=std::to_string((std::stoull(integer(r.query,"page"))-1)*50);
            return {200,json(db.select("SELECT * FROM v_category_events"+filter+" ORDER BY event_at DESC,source_event_id DESC LIMIT 51 OFFSET "+offset))};
        }
        if(r.path=="/api/source-cases"){
            require(p,"source.read");
            auto year=integer(r.query,"year",false),source=field(r.query,"source",4,false);
            auto q=field(r.query,"q",320,false),page=integer(r.query,"page",false);
            if(!year.empty()&&(year.size()!=4||year<"2020"||year>"2024"))throw Error(400,"年份无效");
            if(!source.empty()&&source!="LAPD"&&source!="LASD")throw Error(400,"来源无效");
            auto start=year.empty()?"2020":year;
            auto end=year.empty()?"2025":std::to_string(std::stoi(year)+1);
            std::string where=" WHERE case_time>='"+start+"-01-01' AND case_time<'"+end+"-01-01'";
            if(!source.empty())where+=" AND source_code='"+source+"'";
            if(!q.empty()){
                const char* hex="0123456789abcdef";
                std::string bytes;
                for(unsigned char x:q){bytes+=hex[x>>4];bytes+=hex[x&15];}
                where+=" AND LOCATE(CONVERT(0x"+bytes+" USING utf8mb4) COLLATE utf8mb4_0900_ai_ci,"
                       "CONCAT_WS(CHAR(10),source_case_no,source_status_cn,source_status_code,source_status_desc,"
                       "nature,category_name,source_crime_code,case_type,source_area,address))>0";
            }
            auto number=page.empty()?1ULL:std::stoull(page);
            if(number<1||number>100000)throw Error(400,"页码无效");
            return {200,json(db.select("SELECT * FROM v_source_search"+where+
                " ORDER BY case_time DESC,source_event_id DESC LIMIT 51 OFFSET "+std::to_string((number-1)*50)))};
        }
        throw Error(404,"接口不存在");
    }
    auto f=parseForm(r.body);
    if(r.path=="/api/logout"){std::lock_guard<std::mutex>guard(sessionsMutex);if(sessions.erase(s->token))writeAudit(s->user,"主动退出","用户退出登录");return {200,"{\"ok\":true}","application/json; charset=utf-8","crime_session=; Max-Age=0; HttpOnly; SameSite=Strict; Path=/"};}
    if(r.path=="/api/cases/create"){
        require(p,"case.write");db.call("CALL sp_area_create(?,?,?,?,?,?,?,@created_case)",{field(f,"case_no",30),field(f,"case_type",30),date(f,"case_time"),integer(f,"district_id"),field(f,"address",200),date(f,"file_time"),optional(field(f,"case_desc",4000,false))});
        return {200,"{\"ok\":true,\"result\":"+json(db.select("SELECT @created_case AS case_id"))+"}"};
    }
    if(r.path=="/api/cases/update"){
        require(p,"case.write");auto status=field(f,"case_status",20);if(status!="filed"&&status!="investigating"&&status!="closed")throw Error(400,"无效案件状态");
        auto id=integer(f,"case_id");requireEditableCase(db,id);
        db.call("CALL sp_area_update(?,?,?,?)",{id,status,optional(date(f,"close_time",false)),optional(field(f,"case_desc",4000,false))});
    }else if(r.path=="/api/duty"){
        require(p,"case.manage_district");
        auto region=field(f,"region_code",5);
        if(region!="LAPD"&&region!="LASD"&&region!="NONE")throw Error(400,"无效辖区");
        db.call("CALL sp_set_area_duty(?,?)",{integer(f,"user_id"),region});
    }else if(r.path=="/api/cases/delete"){
        require(p,"case.manage_district");db.call("CALL sp_delete_case(?)",{integer(f,"case_id")});
    }else if(r.path=="/api/reports/create"){
        require(p,"analysis.run");db.call("CALL sp_request_analysis_area(?,?,?,?,@created_request)",{date(f,"start_time"),date(f,"end_time"),std::nullopt,optional(field(f,"case_type",30,false))});
        auto rows=db.select("SELECT @created_request AS request_id");auto id=rows.empty()?"":value(rows[0],"request_id");if(id.empty())throw Error(500,"分析请求未创建");
        db.call("CALL sp_case_digest(?)",{id});return {200,"{\"ok\":true,\"request_id\":"+quote(id)+"}"};
    }else if(r.path=="/api/reports/remove"){
        require(p,"analysis.run");db.call("CALL sp_remove_my_report(?)",{integer(f,"request_id")});
    }else if(r.path=="/api/reports/generate"){
        require(p,"analysis.run");db.call("CALL sp_case_digest(?)",{integer(f,"request_id")});
    }else if(r.path=="/api/accounts/create"){
        require(p,"account.manage");
        auto user=field(f,"username",30), role=field(f,"role_code",10);
        auto password=field(f,"password",64);
        if(role!="manager"&&role!="officer")throw Error(400,"请选择办案或管理人员");
        try{db.call("CALL sp_create_staff(?,?,?)",{user,role,password});}
        catch(const Error&){throw Error(400,"开通失败，请检查账号是否重复、密码要求及数据库授权");}
    }else if(r.path=="/api/accounts/status"){
        require(p,"account.manage");auto status=field(f,"account_status",20);if(status!="active"&&status!="disable")throw Error(400,"无效账号状态");db.call("CALL sp_set_account_status(?,?)",{integer(f,"user_id"),status});
    }else if(r.path=="/api/accounts/role"){
        require(p,"account.manage");auto action=field(f,"action",10),role=field(f,"role_code",30);if(role!="officer"&&role!="manager"&&role!="technician"&&role!="public")throw Error(400,"无效角色");
        if(action!="assign"&&action!="revoke")throw Error(400,"无效操作");db.call(action=="assign"?"CALL sp_assign_role(?,?)":"CALL sp_revoke_role(?,?)",{integer(f,"user_id"),role});
    }else throw Error(404,"接口不存在");
    return {200,"{\"ok\":true}"};
    };
    try{
        auto response=dispatch();
        logResult(response.status);
        return response;
    }catch(const Error& e){logResult(e.status);throw;}
    catch(...){logResult(500);throw;}
}
void sendResponse(SOCKET fd,const Response&r){
    const char*reason=r.status==200?"OK":r.status==401?"Unauthorized":r.status==403?"Forbidden":r.status==404?"Not Found":"Request Error";
    std::string data="HTTP/1.1 "+std::to_string(r.status)+" "+reason+"\r\nContent-Type: "+r.type+"\r\nContent-Length: "+std::to_string(r.body.size())+"\r\nConnection: close\r\nCache-Control: no-store\r\nX-Content-Type-Options: nosniff\r\nX-Frame-Options: DENY\r\nContent-Security-Policy: default-src 'self'; img-src 'self' https://tile.openstreetmap.org https://basemaps.cartocdn.com; script-src 'self'; style-src 'self'; object-src 'none'; base-uri 'none'; frame-ancestors 'none'\r\n";
    if(!r.cookie.empty())data+="Set-Cookie: "+r.cookie+"\r\n";data+="\r\n"+r.body;
    size_t pos=0;while(pos<data.size()){int n=send(fd,data.data()+pos,static_cast<int>(std::min<size_t>(65536,data.size()-pos)),0);if(n<=0)break;pos+=n;}
}
std::atomic<int>workers{0};
void worker(SOCKET fd){
    struct Cleanup{SOCKET fd;~Cleanup(){closesocket(fd);mysql_thread_end();--workers;}}cleanup{fd};mysql_thread_init();
    DWORD timeout=10000;setsockopt(fd,SOL_SOCKET,SO_RCVTIMEO,reinterpret_cast<const char*>(&timeout),sizeof timeout);setsockopt(fd,SOL_SOCKET,SO_SNDTIMEO,reinterpret_cast<const char*>(&timeout),sizeof timeout);
    try{sendResponse(fd,handle(readRequest(fd)));}catch(const Error&e){sendResponse(fd,{e.status,"{\"error\":"+quote(e.what())+"}","application/json; charset=utf-8",e.status==401?"crime_session=; Max-Age=0; HttpOnly; SameSite=Strict; Path=/":""});}catch(const std::exception&){sendResponse(fd,{500,"{\"error\":\"服务器处理失败，请重试\"}"});}
}
int main(int argc,char**argv){
    SetConsoleOutputCP(CP_UTF8);
    try{
        if(argc>1){port=std::stoi(argv[1]);if(port<1024||port>65535)throw std::runtime_error("端口必须在1024至65535之间");}
        wchar_t module[MAX_PATH];GetModuleFileNameW(nullptr,module,MAX_PATH);webRoot=std::filesystem::path(module).parent_path()/L"web";
        if(!std::filesystem::is_regular_file(webRoot/L"index.html"))throw std::runtime_error("未找到web/index.html，请通过启动脚本运行");
        if(mysql_library_init(0,nullptr,nullptr))throw std::runtime_error("MySQL客户端初始化失败");
        WSADATA wsa;if(WSAStartup(MAKEWORD(2,2),&wsa))throw std::runtime_error("Winsock初始化失败");
        SOCKET listener=socket(AF_INET,SOCK_STREAM,IPPROTO_TCP);if(listener==INVALID_SOCKET)throw std::runtime_error("无法创建监听套接字");
        BOOL exclusive=TRUE;setsockopt(listener,SOL_SOCKET,SO_EXCLUSIVEADDRUSE,reinterpret_cast<const char*>(&exclusive),sizeof exclusive);
        sockaddr_in address{};address.sin_family=AF_INET;address.sin_port=htons(static_cast<u_short>(port));inet_pton(AF_INET,"127.0.0.1",&address.sin_addr);
        if(bind(listener,reinterpret_cast<sockaddr*>(&address),sizeof address)==SOCKET_ERROR||listen(listener,SOMAXCONN)==SOCKET_ERROR){closesocket(listener);throw std::runtime_error("端口被占用或监听权限不足，请更换端口");}
        std::cout<<"城市犯罪事件管理系统\n访问 http://127.0.0.1:"<<port<<"\n数据库：127.0.0.1:3306 / crime_management\n关闭窗口或按Ctrl+C停止。\n"<<std::flush;
        std::thread([]{
            mysql_thread_init();
            for(;;){std::this_thread::sleep_for(std::chrono::seconds(30));expireSessions();}
        }).detach();
        for(;;){SOCKET fd=accept(listener,nullptr,nullptr);if(fd==INVALID_SOCKET)continue;if(workers.fetch_add(1)>=32){--workers;closesocket(fd);continue;}try{std::thread(worker,fd).detach();}catch(...){--workers;closesocket(fd);}}
    }catch(const std::exception&e){std::cerr<<e.what()<<"\n";return 1;}
}
