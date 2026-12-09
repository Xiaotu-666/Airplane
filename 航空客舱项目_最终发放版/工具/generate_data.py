"""Deterministic synthetic project fixtures. Never reads enterprise reference records."""
from pathlib import Path
from datetime import date, datetime, timedelta
from collections import defaultdict, Counter
from decimal import Decimal, ROUND_HALF_UP
import csv, json, random, hashlib, sqlite3, argparse

SEED = 20261112
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT if Path(__file__).resolve().parent.name == '工具' else ROOT / '项目交付包'

SCHEMA = {
 'organizations': ('personnel', [('org_id','TEXT','组织编码'),('parent_id','TEXT','上级编码，根节点为空'),('org_type','TEXT','COMPANY BASE TEAM'),('org_name','TEXT','虚构组织名称')], 'org_id'),
 'employees': ('personnel', [('employee_id','TEXT','模拟员工编码'),('display_name','TEXT','明确标注模拟的姓名'),('base_id','TEXT','归属基地'),('team_id','TEXT','归属乘务队'),('qualification','TEXT','MANAGER CABIN CREW PROBATION TRAINEE'),('hire_date','TEXT','入职日期'),('status','TEXT','ACTIVE')], 'employee_id'),
 'assignments': ('personnel', [('assignment_id','TEXT','派驻编码'),('employee_id','TEXT','员工编码'),('home_base_id','TEXT','原属基地'),('destination_base_id','TEXT','派驻基地'),('position_code','TEXT','岗位资格'),('start_at','TEXT','开始时间，闭区间'),('end_at','TEXT','结束时间，闭区间'),('status','TEXT','APPROVED')], 'assignment_id'),
 'attendance': ('personnel', [('attendance_id','TEXT','考勤汇总编码'),('employee_id','TEXT','员工编码'),('period_id','TEXT','归属考核月'),('duty_days','INTEGER','工作天数'),('absence_days','INTEGER','缺勤天数'),('flight_minutes','INTEGER','飞行分钟，排序使用整数'),('flight_count','INTEGER','航班执行次数')], 'attendance_id'),
 'users': ('identity', [('user_id','TEXT','用户编码'),('username','TEXT','模拟登录名，无密码'),('employee_id','TEXT','员工账号关联，管理账号为空'),('role_code','TEXT','角色'),('scope_type','TEXT','ALL TEAM SELF'),('scope_id','TEXT','数据权限范围编码')], 'user_id'),
 'rules': ('event', [('rule_id','TEXT','规则编码'),('rule_version','TEXT','规则版本'),('category','TEXT','考核类别'),('rule_name','TEXT','事件名称'),('points','DECIMAL(10,2)','有符号分值'),('effective_from','TEXT','生效日'),('effective_to','TEXT','失效日')], 'rule_id,rule_version'),
 'events': ('event', [('event_id','TEXT','事件编码'),('employee_id','TEXT','员工编码'),('rule_id','TEXT','规则编码'),('rule_version','TEXT','规则版本快照'),('source_type','TEXT','DOCUMENT NOTICE'),('occurred_on','TEXT','事件发生日'),('issued_on','TEXT','公文发文日期，NOTICE为空'),('received_on','TEXT','接收日期'),('flight_no','TEXT','SIM开头虚构航班'),('points_snapshot','DECIMAL(10,2)','已审核事件的规则分值快照'),('status','TEXT','DRAFT SUBMITTED APPROVED REJECTED'),('source_no','TEXT','虚构来源单号，唯一业务去重键'),('description','TEXT','预设的纯虚构描述')], 'event_id'),
 'event_reviews': ('event', [('review_id','TEXT','历史模拟审核编码'),('event_id','TEXT','事件编码'),('submitter_user_id','TEXT','提交人模拟账号'),('reviewer_user_id','TEXT','审核人模拟账号'),('reviewed_at','TEXT','审核时刻'),('decision','TEXT','APPROVE REJECT'),('comment','TEXT','纯虚构审核意见')], 'review_id'),
 'periods': ('performance', [('period_id','TEXT','YYYY-MM'),('start_on','TEXT','上月26日'),('end_on','TEXT','当月25日'),('rule_set_version','TEXT','CABIN-1.1')], 'period_id'),
 'monthly_expected': ('baseline', [('result_id','TEXT','基准结果编码'),('employee_id','TEXT','员工编码'),('period_id','TEXT','考核月'),('base_id','TEXT','归属基地快照'),('group_code','TEXT','合并后的排名群体'),('approved_event_count','INTEGER','纳入已审核事件数'),('event_points','DECIMAL(10,2)','事件净加减分'),('attendance_points','DECIMAL(10,2)','月度全勤分'),('raw_score','DECIMAL(10,2)','裸分'),('total_score','DECIMAL(10,2)','100加裸分'),('flight_minutes','INTEGER','飞行分钟'),('rank_no','INTEGER','竞争排名，1,1,3'),('group_size','INTEGER','排名群体人数'),('grade','TEXT','A B C D E'),('version','INTEGER','本包基准版本1')], 'result_id'),
 'aggregate_expected': ('baseline', [('result_id','TEXT','汇总编码'),('employee_id','TEXT','员工编码'),('cycle_id','TEXT','2025-H1 2025-H2 2025-Y'),('base_id','TEXT','归属基地'),('group_code','TEXT','排名群体'),('work_months','INTEGER','有工作时间的月份数'),('raw_sum','DECIMAL(10,2)','有工作月份的月度裸分之和'),('bonus','DECIMAL(10,2)','半年2分，年度4分'),('total_score','DECIMAL(10,2)','100+(raw_sum+bonus)/work_months'),('flight_minutes','INTEGER','周期飞行分钟合计'),('rank_no','INTEGER','竞争排名'),('group_size','INTEGER','群体人数'),('grade','TEXT','A B C D E')], 'result_id'),
 'publications': ('workflow', [('publication_id','TEXT','公示编码'),('period_id','TEXT','考核月'),('scope_type','TEXT','ALL BASE'),('scope_id','TEXT','公司或基地编码'),('result_version','INTEGER','已审核结果版本'),('status','TEXT','PUBLICIZED FINALIZED'),('start_at','TEXT','公示开始'),('end_at','TEXT','公示结束，不含此时刻'),('approved_by','TEXT','模拟审核人用户编码')], 'publication_id'),
 'appeals': ('workflow', [('appeal_id','TEXT','申诉编码'),('publication_id','TEXT','所针对公示'),('employee_id','TEXT','申诉员工'),('submitted_at','TEXT','提交时刻'),('reason','TEXT','纯虚构申诉内容'),('status','TEXT','SUBMITTED REJECTED'),('resolution','TEXT','驳回理由，待办为空')], 'appeal_id'),
}

def write_csv(path, headers, rows):
 path.parent.mkdir(parents=True, exist_ok=True)
 with path.open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=headers);w.writeheader();w.writerows(rows)

def load_csv(path):
 with path.open(encoding='utf-8-sig',newline='') as f:return list(csv.DictReader(f))

def month_for(day):
 d=date.fromisoformat(day)
 if d.day>=26:d=(d.replace(day=1)+timedelta(days=32)).replace(day=1)
 return d.strftime('%Y-%m')

def money(x):return format(Decimal(str(x)).quantize(Decimal('.01'),rounding=ROUND_HALF_UP),'f')

def groups(employees):
 result={}
 for base in sorted({e['base_id'] for e in employees}):
  buckets={q:[e for e in employees if e['base_id']==base and e['qualification']==q] for q in ['MANAGER','CABIN','CREW','PROBATION','TRAINEE']}
  for q in ['TRAINEE','PROBATION']:
   if buckets[q] and len(buckets[q])<35:
    target='PROBATION' if q=='TRAINEE' else 'CREW'
    buckets[target]+=buckets[q];buckets[q]=[]
  for q,es in buckets.items():
   for e in es:result[e['employee_id']]=q
 return result

def ranked(rows):
 rows=sorted(rows,key=lambda r:(-Decimal(str(r['total_score'])),-int(r['flight_minutes']),r['employee_id']))
 previous=None;rank=0;n=len(rows)
 cut=[(n*p+99)//100 for p in [10,30,90,95]]
 for i,r in enumerate(rows,1):
  pair=(Decimal(str(r['total_score'])),int(r['flight_minutes']))
  if pair!=previous:rank=i
  previous=pair;r['rank_no']=rank;r['group_size']=n
  r['grade']='A' if rank<=cut[0] else 'B' if rank<=cut[1] else 'C' if rank<=cut[2] else 'D' if rank<=cut[3] else 'E'
 return rows

def compute(data):
 emps=data['employees'];grp=groups(emps);lookup={e['employee_id']:e for e in emps}
 pts=defaultdict(Decimal);counts=Counter()
 for e in data['events']:
  if e['status']!='APPROVED':continue
  period=month_for(e['issued_on'] if e['source_type']=='DOCUMENT' else e['received_on'])
  key=(e['employee_id'],period);pts[key]+=Decimal(e['points_snapshot']);counts[key]+=1
 monthly=[]
 period_groups={}
 for period in data['periods']:
  active_ids={a['employee_id'] for a in data['attendance'] if a['period_id']==period['period_id'] and int(a['duty_days'])>0}
  period_groups[period['period_id']]=groups([e for e in emps if e['employee_id'] in active_ids])
 for a in data['attendance']:
  if int(a['duty_days'])<=0:continue
  emp=lookup[a['employee_id']];key=(a['employee_id'],a['period_id']);ap=Decimal(1 if int(a['absence_days'])==0 else 0)
  raw=pts[key]+ap
  monthly.append(dict(result_id='MR-'+a['attendance_id'],employee_id=a['employee_id'],period_id=a['period_id'],base_id=emp['base_id'],group_code=period_groups[a['period_id']][a['employee_id']],approved_event_count=counts[key],event_points=money(pts[key]),attendance_points=money(ap),raw_score=money(raw),total_score=money(100+raw),flight_minutes=int(a['flight_minutes']),version=1))
 by=defaultdict(list)
 for r in monthly:by[(r['period_id'],r['base_id'],r['group_code'])].append(r)
 monthly=[r for k in sorted(by) for r in ranked(by[k])]
 aggregate=[]
 for cycle,months in [('2025-H1',range(1,7)),('2025-H2',range(7,13)),('2025-Y',range(1,13))]:
  for emp in emps:
   ms=[r for r in monthly if r['employee_id']==emp['employee_id'] and int(r['period_id'][5:]) in months]
   if not ms:continue
   bonus=Decimal((4 if len(months)==12 else 2) if len(ms)==len(months) and all(Decimal(r['attendance_points'])==1 for r in ms) else 0)
   raw=sum((Decimal(r['raw_score']) for r in ms),Decimal(0))
   aggregate.append(dict(result_id='AR-'+cycle+'-'+emp['employee_id'],employee_id=emp['employee_id'],cycle_id=cycle,base_id=emp['base_id'],group_code=grp[emp['employee_id']],work_months=len(ms),raw_sum=money(raw),bonus=money(bonus),total_score=money(100+(raw+bonus)/len(ms)),flight_minutes=sum(int(r['flight_minutes']) for r in ms)))
 by=defaultdict(list)
 for r in aggregate:by[(r['cycle_id'],r['base_id'],r['group_code'])].append(r)
 return monthly,[r for k in sorted(by) for r in ranked(by[k])]

def build():
 rng=random.Random(SEED);data={k:[] for k in SCHEMA}
 data['organizations']=[dict(org_id='CO-SIM',parent_id='',org_type='COMPANY',org_name='云岚航空')]
 for b in range(1,5):
  data['organizations'].append(dict(org_id=f'BASE-{b:02}',parent_id='CO-SIM',org_type='BASE',org_name=f'模拟基地{b:02}'))
  for t in range(1,4):data['organizations'].append(dict(org_id=f'TEAM-{b:02}-{t:02}',parent_id=f'BASE-{b:02}',org_type='TEAM',org_name=f'模拟基地{b:02}乘务队{t:02}'))
 for i in range(1,241):
  b=(i-1)//60+1;offset=(i-1)%60
  q='MANAGER' if offset<8 else 'CABIN' if offset<14 else 'CREW' if offset<44 else 'PROBATION' if offset<54 else 'TRAINEE'
  data['employees'].append(dict(employee_id=f'SIM-E{i:04}',display_name=f'模拟员工{i:04}',base_id=f'BASE-{b:02}',team_id=f'TEAM-{b:02}-{offset//20+1:02}',qualification=q,hire_date=f'{2020+i%4}-01-01',status='ACTIVE'))
  data['users'].append(dict(user_id=f'U-E{i:04}',username=f'sim_emp_{i:04}',employee_id=f'SIM-E{i:04}',role_code='EMPLOYEE',scope_type='SELF',scope_id=f'SIM-E{i:04}'))
 for role,uid in [('SYSTEM_ADMIN','U-ADMIN'),('DEPT_REVIEWER','U-REVIEW'),('AUDITOR','U-AUDIT')]:data['users'].append(dict(user_id=uid,username='sim_'+role.lower(),employee_id='',role_code=role,scope_type='ALL',scope_id='CO-SIM'))
 for b in range(1,5):
  for t in range(1,4):
   for role in ['TEAM_ASSISTANT','TEAM_LEADER']:
    uid=f'U-{role}-{b:02}-{t:02}'
    data['users'].append(dict(user_id=uid,username=f'sim_{role.lower()}_{b:02}_{t:02}',employee_id='',role_code=role,scope_type='TEAM',scope_id=f'TEAM-{b:02}-{t:02}'))
 raw_rules=[('SAFETY','安全建议采纳',2),('SERVICE','服务表扬',2),('SERVICE','服务流程差错',-2),('FLIGHT_OPERATION','运行准备不规范',-3),('FLIGHT_PERFORMANCE','日志填写差错',-1),('ATTENDANCE','迟到',-1),('COST','节支建议采纳',1),('CONDUCT','工作执行不规范',-2),('TRAINING','培训考核不合格',-2),('CONTRIBUTION','宣传活动协助',1),('SERVICE','专业形象检查不合格',-1),('SAFETY','安全流程差错',-4)]
 for i,(cat,name,points) in enumerate(raw_rules,1):data['rules'].append(dict(rule_id=f'RULE-{i:02}',rule_version='1.0',category=cat,rule_name=name,points=money(points),effective_from='2024-12-26',effective_to='2025-12-25'))
 for month in range(1,13):
  end=date(2025,month,25);start=date(2024,12,26) if month==1 else date(2025,month-1,26)
  pid=f'2025-{month:02}'
  data['periods'].append(dict(period_id=pid,start_on=start.isoformat(),end_on=end.isoformat(),rule_set_version='CABIN-1.1'))
  for i,emp in enumerate(data['employees'],1):
   absence=0 if i%10==0 or rng.random()<.82 else rng.randint(1,3)
   data['attendance'].append(dict(attendance_id=f'AT-{month:02}-{i:04}',employee_id=emp['employee_id'],period_id=pid,duty_days=rng.randint(16,24),absence_days=absence,flight_minutes=rng.randint(2400,6000),flight_count=rng.randint(8,25)))
   for _ in range(rng.randint(1,4)):
    rule=rng.choice(data['rules']);day=start+timedelta(days=rng.randrange((end-start).days+1));eid=f'EV-{len(data["events"])+1:06}'
    source=rng.choice(['DOCUMENT','NOTICE']);status=rng.choices(['APPROVED','SUBMITTED','DRAFT','REJECTED'],[80,10,5,5])[0]
    data['events'].append(dict(event_id=eid,employee_id=emp['employee_id'],rule_id=rule['rule_id'],rule_version='1.0',source_type=source,occurred_on=(day-timedelta(days=2)).isoformat(),issued_on=day.isoformat() if source=='DOCUMENT' else '',received_on=(day+timedelta(days=2)).isoformat() if source=='DOCUMENT' else day.isoformat(),flight_no=f'SIM{rng.randint(1000,9999)}',points_snapshot=rule['points'],status=status,source_no='SIM-SRC-'+eid,description=f'模拟业务事件：{rule["rule_name"]}。'))
  pub_start=end+timedelta(days=5)
  data['publications'].append(dict(publication_id=f'PUB-{month:02}',period_id=pid,scope_type='ALL',scope_id='CO-SIM',result_version=1,status='PUBLICIZED' if month==12 else 'FINALIZED',start_at=pub_start.isoformat()+'T09:00:00+08:00',end_at=(pub_start+timedelta(days=2)).isoformat()+'T09:00:00+08:00',approved_by='U-REVIEW'))
 for i,emp in enumerate(data['employees'][:48],1):
  start=date(2025,2+(i%10),5);dest=int(emp['base_id'][-2:])%4+1
  data['assignments'].append(dict(assignment_id=f'AS-{i:04}',employee_id=emp['employee_id'],home_base_id=emp['base_id'],destination_base_id=f'BASE-{dest:02}',position_code=emp['qualification'],start_at=start.isoformat()+'T00:00:00+08:00',end_at=(start+timedelta(days=4)).isoformat()+'T23:59:59+08:00',status='APPROVED'))
 for i in range(1,13):
  pub=data['publications'][i-1]
  data['appeals'].append(dict(appeal_id=f'AP-{i:04}',publication_id=pub['publication_id'],employee_id=f'SIM-E{i:04}',submitted_at=pub['start_at'][:10]+'T10:00:00+08:00',reason='模拟数据：申请核对本月事件计分。',status='SUBMITTED' if i==12 else 'REJECTED',resolution='' if i==12 else '模拟复核：已审核事件与计分明细一致。'))
 emps={e['employee_id']:e for e in data['employees']}
 for ev in data['events']:
  if ev['status'] not in ['APPROVED','REJECTED']:continue
  emp=emps[ev['employee_id']];suffix=emp['team_id'][5:]
  reviewed_day=date.fromisoformat(ev['received_on'])+timedelta(days=1)
  data['event_reviews'].append(dict(review_id='REV-'+ev['event_id'],event_id=ev['event_id'],submitter_user_id='U-TEAM_ASSISTANT-'+suffix,reviewer_user_id='U-TEAM_LEADER-'+suffix,reviewed_at=reviewed_day.isoformat()+'T10:00:00+08:00',decision='APPROVE' if ev['status']=='APPROVED' else 'REJECT',comment='模拟历史审核：按规则通过。' if ev['status']=='APPROVED' else '模拟历史审核：证据不足退回。'))
 data['monthly_expected'],data['aggregate_expected']=compute(data)
 for table,(_,cols,_) in SCHEMA.items():
  folder='02_核对基准' if table.endswith('_expected') else '01_业务数据'
  write_csv(OUT/'02_数据包'/folder/f'{table}.csv',[c[0] for c in cols],data[table])
 bad=[dict(case_id='BAD-01',error_code='UNKNOWN_EMPLOYEE',employee_id='SIM-NOT-EXIST',rule_id='RULE-02',source_type='NOTICE',issued_on='',received_on='2025-03-25',points_snapshot='2.00',source_no='SIM-BAD-01'),dict(case_id='BAD-02',error_code='INVALID_DATE',employee_id='SIM-E0001',rule_id='RULE-02',source_type='NOTICE',issued_on='',received_on='2025-02-30',points_snapshot='2.00',source_no='SIM-BAD-02'),dict(case_id='BAD-03',error_code='UNKNOWN_RULE',employee_id='SIM-E0001',rule_id='RULE-99',source_type='NOTICE',issued_on='',received_on='2025-03-25',points_snapshot='2.00',source_no='SIM-BAD-03'),dict(case_id='BAD-04',error_code='POINTS_MISMATCH',employee_id='SIM-E0001',rule_id='RULE-02',source_type='NOTICE',issued_on='',received_on='2025-03-25',points_snapshot='99.00',source_no='SIM-BAD-04'),dict(case_id='BAD-05',error_code='MISSING_ISSUED_DATE',employee_id='SIM-E0001',rule_id='RULE-02',source_type='DOCUMENT',issued_on='',received_on='2025-03-25',points_snapshot='2.00',source_no='SIM-BAD-05')]
 first=data['events'][0]
 bad.append(dict(case_id='BAD-06',error_code='DUPLICATE_SOURCE',**{k:first[k] for k in bad[0] if k not in ['case_id','error_code']}))
 invalid=[];invalid_expected=[]
 for i,b in enumerate(bad,2):
  row=dict(first);row['event_id']=f'SIM-BAD-EV-{i:02}'
  row.update({k:v for k,v in b.items() if k not in ['case_id','error_code']})
  invalid.append(row);invalid_expected.append(dict(row_number=i,case_id=b['case_id'],expected_error=b['error_code']))
 write_csv(OUT/'02_数据包/03_异常与边界/invalid_events.csv',list(first),invalid)
 write_csv(OUT/'02_数据包/03_异常与边界/invalid_events_expected.csv',list(invalid_expected[0]),invalid_expected)
 dates=[dict(case_id='DATE-01',source_type='DOCUMENT',issued_on='2025-03-25',received_on='2025-03-26',expected_period='2025-03'),dict(case_id='DATE-02',source_type='DOCUMENT',issued_on='2025-03-26',received_on='2025-03-27',expected_period='2025-04'),dict(case_id='DATE-03',source_type='NOTICE',issued_on='',received_on='2025-03-25',expected_period='2025-03'),dict(case_id='DATE-04',source_type='NOTICE',issued_on='',received_on='2025-03-26',expected_period='2025-04')]
 write_csv(OUT/'02_数据包/03_异常与边界/period_cases.csv',list(dates[0]),dates)
 rank_cases=[]
 for n in [1,5,6,9,10,34,35,40]:
  rows=[dict(employee_id=f'SIM-T{i:03}',total_score=money(120-i),flight_minutes=3000) for i in range(1,n+1)]
  for r in ranked(rows):rank_cases.append(dict(case_id=f'RANK-N{n:02}',**r))
 for r in ranked([dict(employee_id='SIM-T001',total_score='110.00',flight_minutes=4000),dict(employee_id='SIM-T002',total_score='110.00',flight_minutes=4000),dict(employee_id='SIM-T003',total_score='110.00',flight_minutes=3000),dict(employee_id='SIM-T004',total_score='109.00',flight_minutes=5000)]):rank_cases.append(dict(case_id='RANK-TIE',**r))
 write_csv(OUT/'02_数据包/03_异常与边界/ranking_cases.csv',list(rank_cases[0]),rank_cases)
 # 35-person merge threshold fixture: cohort identity is base_id, not case_id.
 merge=[]
 for n in [34,35]:
  base=f'MERGE-{n}'
  fixture=[dict(employee_id=f'SIM-M{n}-{i:03}',base_id=base,qualification='TRAINEE' if i<=n else 'PROBATION' if i<=n+5 else 'CREW') for i in range(1,n+46)]
  mapping=groups(fixture)
  merge += [dict(**r,expected_group=mapping[r['employee_id']]) for r in fixture]
 write_csv(OUT/'02_数据包/03_异常与边界/grouping_cases.csv',list(merge[0]),merge)

 fixtures=[]
 examples=[('AG-01','2025-H1',[2]*6,[1]*6,[1]*6),('AG-02','2025-Y',[2]*12,[1]*12,[1]*12),('AG-03','2025-H1',[0]*6,[0]*6,[0]*6),('AG-04','2025-H1',[2,2,2,0,0,0],[1,1,1,0,0,0],[1,1,1,0,0,0]),('AG-05','2025-H1',[2]*6,[1,1,1,1,1,0],[1]*6),('AG-06','2025-H1',[0,0,0,0,0,1],[0]*6,[1]*6)]
 for case,cycle,raw,full,worked in examples:
  count=sum(worked);bonus=(4 if len(raw)==12 else 2) if all(worked) and all(full) else 0
  raw_sum=sum(v for v,w in zip(raw,worked) if w)
  fixtures.append(dict(case_id=case,cycle_id=cycle,monthly_raw=';'.join(map(str,raw)),monthly_full=';'.join(map(str,full)),monthly_worked=';'.join(map(str,worked)),records_complete='YES',expected_work_months=count,expected_raw_sum=money(raw_sum),expected_bonus=money(bonus),expected_score=money(100+Decimal(raw_sum+bonus)/count) if count else '',expected_status='CALCULATED' if count else 'NOT_PARTICIPATING'))
 fixtures.append(dict(case_id='AG-07',cycle_id='2025-H1',monthly_raw='2;2;2;2;2',monthly_full='1;1;1;1;1',monthly_worked='1;1;1;1;1',records_complete='NO',expected_work_months='',expected_raw_sum='',expected_bonus='',expected_score='',expected_status='MISSING_ATTENDANCE'))
 write_csv(OUT/'02_数据包/03_异常与边界/aggregate_cases.csv',list(fixtures[0]),fixtures)
 clock_cases=[]
 for code,instant,allowed in [('CL-01','2025-03-30T08:59:59+08:00','NO'),('CL-02','2025-03-30T09:00:00+08:00','YES'),('CL-03','2025-04-01T08:59:59+08:00','YES'),('CL-04','2025-04-01T09:00:00+08:00','NO')]:
  clock_cases.append(dict(case_id=code,start_at='2025-03-30T09:00:00+08:00',end_at='2025-04-01T09:00:00+08:00',clock_at=instant,expected_can_appeal=allowed))
 write_csv(OUT/'02_数据包/03_异常与边界/publication_clock_cases.csv',list(clock_cases[0]),clock_cases)
 assignment_cases=[]
 for code,start,end,status in [('AS-BOUND-01','2025-05-09T23:59:59+08:00','2025-05-12T10:00:00+08:00','OVERLAP'),('AS-BOUND-02','2025-05-10T00:00:00+08:00','2025-05-12T10:00:00+08:00','VALID'),('AS-BOUND-03','2025-05-10T00:00:00+08:00','2025-05-09T00:00:00+08:00','INVALID_RANGE')]:
  assignment_cases.append(dict(case_id=code,existing_start_at='2025-05-05T00:00:00+08:00',existing_end_at='2025-05-09T23:59:59+08:00',new_start_at=start,new_end_at=end,expected_status=status))
 write_csv(OUT/'02_数据包/03_异常与边界/assignment_cases.csv',list(assignment_cases[0]),assignment_cases)

 schema_doc=[]
 for table,(service,cols,pk) in SCHEMA.items():
  schema_doc.append(f'## {table}\n\n所属：{service}。主键：{pk}。\n\n| 字段 | 类型 | 含义 |\n| --- | --- | --- |')
  schema_doc += [f'| {n} | {t} | {desc} |' for n,t,desc in cols]
  schema_doc.append('')
 (OUT/'03_技术与验收').mkdir(parents=True,exist_ok=True)
 (OUT/'03_技术与验收/数据字典.md').write_text('# 项目数据字典\n\nCSV为UTF-8 BOM，空字段表示缺失或不适用，不自动等同于0。所有记录完全虚构。日期为ISO格式，时间带+08:00；分值保留2位，飞行时长统一为分钟。外部编码仅逻辑关联，跨服务不得建立数据库外键。SQL为参考物理模型，开发团队可调整但需保持导入兼容。\n\n'+'\n'.join(schema_doc),encoding='utf-8')
 sql_files={s:[] for s in ['identity','personnel','event','performance','workflow']}
 sql_files['performance'].append('-- 仅导入periods；核对结果不可预装成系统计算结果。')
 for table,(service,cols,pk) in SCHEMA.items():
  if service=='baseline':continue
  lines=[f'CREATE TABLE IF NOT EXISTS `{table}` (']
  for n,t,desc in cols:
   sqltype=('DATE' if n.endswith('_on') or n.endswith('_date') or n in ['effective_from','effective_to'] else 'VARCHAR(300)') if t=='TEXT' else t
   optional=(table,n) in {('organizations','parent_id'),('users','employee_id'),('events','issued_on'),('appeals','resolution')}
   lines.append(f'  `{n}` {sqltype}'+(' NULL' if optional else ' NOT NULL')+',')
  lines.append('  PRIMARY KEY ('+','.join('`'+k+'`' for k in pk.split(','))+')\n);')
  sql_files[service].append('\n'.join(lines))
  # Keep enterprise-like uniqueness in service-local tables.
  if table=='attendance':sql_files[service].append('CREATE UNIQUE INDEX ux_attendance_employee_period ON attendance(employee_id,period_id);')
  if table=='events':sql_files[service].append('CREATE UNIQUE INDEX ux_event_source ON events(source_no);')
  if table=='users':sql_files[service].append('CREATE UNIQUE INDEX ux_username ON users(username);')
  for row in data[table]:
   vals=['NULL' if row[n]=='' else "'"+str(row[n]).replace("'","''")+"'" for n,_,_ in cols]
   sql_files[service].append(f'INSERT INTO `{table}` ('+','.join('`'+n+'`' for n,_,_ in cols)+') VALUES ('+','.join(vals)+');')
 for s,lines in sql_files.items():
  path=OUT/'02_数据包/04_SQL参考初始化'/f'{s}.sql';path.parent.mkdir(parents=True,exist_ok=True)
  path.write_text('-- 模拟合成数据；请在独立空数据库执行一次。SQL使用MySQL通用DDL与INSERT。\n-- 不包含CREATE DATABASE、DROP语句、密码或真实企业数据。\n'+'\n\n'.join(lines)+'\n',encoding='utf-8')
 manifest={'dataset_version':'CABIN-1.1','seed':SEED,'synthetic':True,'period':'2024-12-26至2025-12-25','counts':{k:len(v) for k,v in data.items()},'csv_files':[]}
 for p in sorted((OUT/'02_数据包').rglob('*.csv')):manifest['csv_files'].append({'path':str(p.relative_to(OUT)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
 (OUT/'02_数据包/manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf-8')
 return data,manifest

def validate():
 data={}
 for t in SCHEMA:
  folder='02_核对基准' if t.endswith('_expected') else '01_业务数据'
  data[t]=load_csv(OUT/'02_数据包'/folder/f'{t}.csv')
 errors=[];checks=[]
 def check(ok,label):
  checks.append(label)
  if not ok:errors.append(label)
 emp={e['employee_id']:e for e in data['employees']};org={o['org_id']:o for o in data['organizations']};rules={(r['rule_id'],r['rule_version']):r for r in data['rules']};period={p['period_id']:p for p in data['periods']}
 for t,(_,cols,pk) in SCHEMA.items():
  check(len({tuple(r[k] for k in pk.split(',')) for r in data[t]})==len(data[t]),f'{t}主键唯一')
  for r in data[t]:
   if 'employee_id' in r and r['employee_id']:check(r['employee_id'] in emp,f'{t}员工引用有效')
   if 'period_id' in r:check(r['period_id'] in period,f'{t}考核期引用有效')
 for e in emp.values():check(e['base_id'] in org and e['team_id'] in org and org[e['team_id']]['parent_id']==e['base_id'],'组织隶属一致')
 check(len({r['source_no'] for r in data['events']})==len(data['events']),'事件来源号唯一')
 for e in data['events']:
  check((e['rule_id'],e['rule_version']) in rules and Decimal(e['points_snapshot'])==Decimal(rules[(e['rule_id'],e['rule_version'])]['points']),'规则与分值快照一致')
  key=e['issued_on'] if e['source_type']=='DOCUMENT' else e['received_on']
  check(month_for(key) in period,'计分日期落入数据范围')
 for a in data['attendance']:
  p=period[a['period_id']];days=(date.fromisoformat(p['end_on'])-date.fromisoformat(p['start_on'])).days+1
  check(0<int(a['duty_days'])<=days and 0<=int(a['absence_days'])<=days-int(a['duty_days']),'考勤天数合法')
 assignment=defaultdict(list)
 for a in data['assignments']:
  check(a['home_base_id']==emp[a['employee_id']]['base_id'] and a['destination_base_id'] in org and a['home_base_id']!=a['destination_base_id'],'派驻属地有效')
  assignment[a['employee_id']].append((a['start_at'],a['end_at']))
 for spans in assignment.values():
  spans.sort();check(all(spans[i][1]<spans[i+1][0] for i in range(len(spans)-1)),'派驻无重叠')
 monthly,agg=compute(data)
 for t,calculated in [('monthly_expected',monthly),('aggregate_expected',agg)]:
  expected={r['result_id']:r for r in data[t]}
  for r in calculated:check({k:str(v) for k,v in r.items()}==expected[r['result_id']],f'{t}逐字段重算一致')
  check(len(calculated)==len(expected),f'{t}结果数一致')
 # Independent SQL sum and ranking implementation (separate from compute).
 db=sqlite3.connect(':memory:');db.execute('create table scores(emp text, period text, points numeric)')
 for e in data['events']:
  if e['status']=='APPROVED':db.execute('insert into scores values(?,?,?)',(e['employee_id'],month_for(e['issued_on'] if e['source_type']=='DOCUMENT' else e['received_on']),float(e['points_snapshot'])))
 sums={(a,b):Decimal(str(c)) for a,b,c in db.execute('select emp,period,sum(points) from scores group by emp,period')}
 for r in data['monthly_expected']:check(sums.get((r['employee_id'],r['period_id']),Decimal(0))==Decimal(r['event_points']),'独立SQL校验事件合计')
 db.execute('create table ranking(emp text, period text, base text, grp text, score numeric, minutes int)')
 db.executemany('insert into ranking values(?,?,?,?,?,?)',[(r['employee_id'],r['period_id'],r['base_id'],r['group_code'],r['total_score'],r['flight_minutes']) for r in data['monthly_expected']])
 ranks={(a,b):c for a,b,c in db.execute('select emp,period,rank() over(partition by period,base,grp order by score desc,minutes desc) from ranking')}
 for r in data['monthly_expected']:check(ranks[(r['employee_id'],r['period_id'])]==int(r['rank_no']),'独立SQL竞争排名一致')
 for r in load_csv(OUT/'02_数据包/03_异常与边界/period_cases.csv'):check(month_for(r['issued_on'] if r['source_type']=='DOCUMENT' else r['received_on'])==r['expected_period'],'跨期边界一致')
 pub={r['publication_id']:r for r in data['publications']}
 for a in data['appeals']:
  p=pub[a['publication_id']];check(p['start_at']<=a['submitted_at']<p['end_at'],'申诉位于公示期')
 users={u['user_id']:u for u in data['users']};events={e['event_id']:e for e in data['events']}
 for review in data['event_reviews']:
  check(review['event_id'] in events,'事件审核引用有效')
  check(review['submitter_user_id'] in users and review['reviewer_user_id'] in users and review['submitter_user_id']!=review['reviewer_user_id'],'事件提交审核分离')
  check((review['decision']=='APPROVE')==(events[review['event_id']]['status']=='APPROVED'),'审核决定与事件状态一致')
  check(review['reviewed_at'][:10]>=events[review['event_id']]['received_on'],'审核不早于接收日期')
 monthly_by_employee=defaultdict(list)
 for r in data['monthly_expected']:monthly_by_employee[r['employee_id']].append(r)
 for a in data['aggregate_expected']:
  months=range(1,7) if a['cycle_id'].endswith('H1') else range(7,13) if a['cycle_id'].endswith('H2') else range(1,13)
  items=[r for r in monthly_by_employee[a['employee_id']] if int(r['period_id'][-2:]) in months]
  raw=sum((Decimal(r['raw_score']) for r in items),Decimal(0))
  bonus=(4 if len(months)==12 else 2) if len(items)==len(months) and all(Decimal(r['attendance_points'])==1 for r in items) else 0
  check(Decimal(a['total_score'])==(100+(raw+bonus)/len(items)).quantize(Decimal('.01'),rounding=ROUND_HALF_UP),'独立月度明细汇总周期分一致')
 for r in data['monthly_expected']+data['aggregate_expected']:
  n=int(r['group_size']);rank=int(r['rank_no'])
  grade=next((g for p,g in [(10,'A'),(30,'B'),(90,'C'),(95,'D')] if rank*100<=((n*p+99)//100)*100),'E')
  check(r['grade']==grade,'累计边界等级独立校验')
 for u in data['users']:
  check(u['scope_type']!='TEAM' or u['scope_id'] in org and org[u['scope_id']]['org_type']=='TEAM','账号队级范围有效')
  check(u['scope_type']!='SELF' or u['scope_id']==u['employee_id'],'员工个人范围一致')
 # Prove each invalid row has the stated cause using a separate import validator.
 bad=load_csv(OUT/'02_数据包/03_异常与边界/invalid_events.csv')
 exp=load_csv(OUT/'02_数据包/03_异常与边界/invalid_events_expected.csv')
 source_nos={e['source_no'] for e in data['events']}
 for b,x in zip(bad,exp):
  if b['employee_id'] not in emp:code='UNKNOWN_EMPLOYEE'
  elif (b['rule_id'],b['rule_version']) not in rules:code='UNKNOWN_RULE'
  elif b['source_type']=='DOCUMENT' and not b['issued_on']:code='MISSING_ISSUED_DATE'
  else:
   try:
    date.fromisoformat(b['received_on'])
    if b['issued_on']:date.fromisoformat(b['issued_on'])
    code='POINTS_MISMATCH' if Decimal(b['points_snapshot'])!=Decimal(rules[(b['rule_id'],b['rule_version'])]['points']) else 'DUPLICATE_SOURCE' if b['source_no'] in source_nos else 'VALID'
   except ValueError:code='INVALID_DATE'
  check(code==x['expected_error'],'异常样例与预期错误一致')
 manifest=json.loads((OUT/'02_数据包/manifest.json').read_text(encoding='utf-8'))
 for entry in manifest['csv_files']:
  check(hashlib.sha256((OUT/entry['path']).read_bytes()).hexdigest()==entry['sha256'],'CSV文件哈希一致')
 # Scan delivered business data for accidental real identifiers; synthetic naming is stronger than masking.
 check(all(e['display_name'].startswith('模拟员工') and e['employee_id'].startswith('SIM-') for e in emp.values()),'姓名工号全量合成')
 check(all(e['flight_no'].startswith('SIM') and e['description'].startswith('模拟业务事件：') for e in data['events']),'航班与事件全量合成')
 check(sum(Decimal(r['bonus'])>0 for r in data['aggregate_expected'])>0,'含半年度与年度全勤样例')

 for q in load_csv(OUT/'02_数据包/03_异常与边界/aggregate_cases.csv'):
  raw=list(map(Decimal,q['monthly_raw'].split(';')));full=list(map(int,q['monthly_full'].split(';')));worked=list(map(int,q['monthly_worked'].split(';')))
  if q['records_complete']=='NO':
   check(q['expected_status']=='MISSING_ATTENDANCE','汇总缺月阻断样例');continue
  count=sum(worked);bonus=(4 if q['cycle_id'].endswith('Y') else 2) if all(worked) and all(full) else 0
  raw_sum=sum((v for v,w in zip(raw,worked) if w),Decimal(0))
  score=money(100+(raw_sum+bonus)/count) if count else ''
  check(score==q['expected_score'] and str(count)==q['expected_work_months'],'工作月份及零分母边界样例')
 for q in load_csv(OUT/'02_数据包/03_异常与边界/publication_clock_cases.csv'):
  check((datetime.fromisoformat(q['start_at'])<=datetime.fromisoformat(q['clock_at'])<datetime.fromisoformat(q['end_at']))==(q['expected_can_appeal']=='YES'),'公示时钟边界样例')
 for q in load_csv(OUT/'02_数据包/03_异常与边界/assignment_cases.csv'):
  start,end=map(datetime.fromisoformat,[q['new_start_at'],q['new_end_at']]);old_start,old_end=map(datetime.fromisoformat,[q['existing_start_at'],q['existing_end_at']])
  status='INVALID_RANGE' if start>end else 'OVERLAP' if start<=old_end and end>=old_start else 'VALID'
  check(status==q['expected_status'],'派驻闭区间边界样例')
 for pubrow in data['publications']:
  check(pubrow['scope_type']=='ALL' and pubrow['scope_id']=='CO-SIM','历史公示范围明确')
  check(datetime.fromisoformat(pubrow['end_at'])-datetime.fromisoformat(pubrow['start_at'])==timedelta(hours=48),'公示连续48小时')

 report={'passed':not errors,'assertions':len(checks),'distinct_checks':sorted(set(checks)),'failures':sorted(set(errors)),'counts':{t:len(rows) for t,rows in data.items()},'scope':'仅验证数据文件和核对基准，不表示项目系统已实现或已通过验收'}
 (OUT/'02_数据包/数据校验报告.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
 if errors:raise AssertionError(sorted(set(errors)))
 print(json.dumps({'passed':True,'assertions':len(checks),'counts':report['counts']},ensure_ascii=False))
 return report

if __name__=='__main__':
 parser=argparse.ArgumentParser();parser.add_argument('--validate-only',action='store_true');args=parser.parse_args()
 if not args.validate_only:build()
 validate()
