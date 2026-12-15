import json,collections,csv
from pathlib import Path
from fill_offenses import q
names='杀人类 性犯罪类 抢劫类 严重伤害类 一般伤害类 入室盗窃类 普通盗窃类 机动车盗窃类 诈骗与伪造类 财物损坏类 纵火类 毒品犯罪类 武器相关违法类 家庭与未成年人保护类 交通与车辆违法类 公共秩序类 其他违法犯罪类 待分类'.split()
nature=['人身犯罪']*5+['财产犯罪']*5+['公共安全与秩序']*3+['家庭与未成年人保护','交通与车辆','公共安全与秩序','其他违法犯罪','待复核']
lap=[
'110 113','121 122 760 762 805 806 810 814 815 820 821 822 830 840 845 850 860 932 956','210 220','230 231 235 236 250 251','622 623 624 625 626 627','310 320',
'330 331 341 343 345 349 350 351 352 353 410 420 421 440 441 442 443 444 445 446 450 451 452 453 470 471 473 474 475 480 485 487','510 520 522','347 354 649 651 652 653 654 660 662 664 666 668 670 950 951','740 745','648','865','753 756 761 904 906 931','237 812 813 870 922 948','433 438 890','432 437 439 755 880 882 884 886 888 900 901 902 903 933 949','434 435 436 647 661 763 910 920 921 924 926 928 930 940 942 943 944','946 954']
codes={k:i for i,s in enumerate(lap,1) for k in s.split()}
assert len(codes)==140
las=['CRIMINAL HOMICIDE','FORCIBLE RAPE|SEX OFFENSES FELONIES|SEX OFFENSES MISDEMEANORS','ROBBERY','AGGRAVATED ASSAULT','NON-AGGRAVATED ASSAULTS','BURGLARY','LARCENY THEFT','GRAND THEFT AUTO','FORGERY|FRAUD AND NSF CHECKS','VANDALISM','ARSON','NARCOTICS','WEAPON LAWS','OFFENSES AGAINST FAMILY','DRUNK DRIVING VEHICLE / BOAT|VEHICLE / BOATING LAWS','DISORDERLY CONDUCT|GAMBLING|VAGRANCY|LIQUOR LAWS|DRUNK / ALCOHOL / DRUGS','RECEIVING STOLEN PROPERTY|WARRANTS|MISDEMEANORS MISCELLANEOUS|FELONIES MISCELLANEOUS|FEDERAL OFFENSES WITH MONEY|FEDERAL OFFENSES W/O MONEY']
groups={k:i for i,s in enumerate(las,1) for k in s.split('|')}
overrides={k:i for i,s in {1:'338 395',7:'314',9:'302 312 315 330 432 436',13:'333 334',14:'321 327 396',16:'391 392 398 511',18:'308 316 339 399 529 520 521 522 523 331 512'}.items() for k in s.split()}
data=json.loads(Path('database/reference/crime_labels.json').read_text(encoding='utf8'))
rows={};counts=collections.Counter();totals=collections.Counter()
for i,s,k,v,g,p,n in data:
 c=codes[k] if s=='LAPD' else overrides.get(k,groups[g])
 if v=='HOMICIDE, CRIMINAL / NON-CRIMINAL':c=18
 key=s,k,v,g
 mid=rows.setdefault(key,(i,c))[0];counts[mid]+=n;totals[c]+=n
assert len(rows)==396 and sum(totals.values())==1741677
sql=['USE crime_management;',"""CREATE TABLE crime_category(category_id tinyint unsigned PRIMARY KEY,category_code char(3) UNIQUE NOT NULL,nature varchar(40) NOT NULL,category_name varchar(50) UNIQUE NOT NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;"""]
sql.append('INSERT INTO crime_category VALUES '+','.join(f"({i},'C{i:02}',{q(a)},{q(b)})" for i,(a,b) in enumerate(zip(nature,names),1))+';')
sql+=['ALTER TABLE crime_type_mapping ADD category_id tinyint unsigned;','UPDATE crime_type_mapping SET category_id=CASE mapping_id '+' '.join(f'WHEN {i} THEN {c}' for i,c in rows.values())+' END;','ALTER TABLE crime_type_mapping MODIFY category_id tinyint unsigned NOT NULL,ADD FOREIGN KEY(category_id) REFERENCES crime_category(category_id);']
Path('database/app/category_rules.sql').write_text('\n'.join(sql))
with open('犯罪分类映射.csv','w',newline='',encoding='utf-8-sig') as f:
 w=csv.writer(f);w.writerow(['映射编号','来源','原始代码','原始描述','来源大类','犯罪性质','大类编号','统一大类','记录数'])
 for key,(i,c) in sorted(rows.items()):w.writerow([i,*key,nature[c-1],f'C{c:02}',names[c-1],counts[i]])
print(sorted(totals.items()))
