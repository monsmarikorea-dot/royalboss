# UI 파일의 한글 문자열 전부를 T.s로: python3 ui.py list|apply <file...>   (apply는 번역표에 있는 것만)
import sys,re,json,subprocess
import os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from extract import lit_end,convert
TABLE='lib/core/i18n_strings.dart'
def table():
    src=open(TABLE,encoding='utf-8').read()
    return json.loads(re.search(r'/\*JSON\n(.*)\nJSON\*/',src,re.S).group(1))
def real(t): return t.replace('\\n','\n').replace("\\'","'").replace('\\$','$').replace('\\\\','\\')
BAD=('RegExp(','.contains(','ErrorLog.add(','find.','throw ','print(','startsWith(','endsWith(','indexOf(','split(','case ','replaceAll(')
def cands(s):
    res=[];i=0
    while True:
        i=s.find("'",i)
        if i<0: break
        e=lit_end(s,i)
        if e<0: i+=1; continue
        body=s[i+1:e-1]
        ls=s.rfind('\n',0,i)+1; pre=s[ls:i]
        if 'static const' in pre: i=e; continue
        ok=re.search('[가-힣]',body) and not pre.lstrip().startswith('//') and not pre.endswith('r') \
           and not any(b in pre[-40:] for b in BAD) and not pre.endswith('T.s(') and '//' not in pre \
           and not (re.match(r"\s*:", s[e:e+3]) and not pre.rstrip().endswith('?')) and not pre.rstrip().endswith('==') and not pre.rstrip().endswith('import')
        if ok: res.append((i,e,body))
        i=e
    return res
mode=sys.argv[1]; tb=table(); missing=[]
for f in sys.argv[2:]:
    s=open(f,encoding='utf-8').read(); n=0
    for i,e,body in reversed(cands(s)):
        t,a=convert(body); k=real(t)
        if k not in tb:
            missing.append(k); continue
        if mode=='apply':
            s=s[:i]+"T.s('%s'%s)"%(t,(', ['+', '.join(a)+']') if a else '')+s[e:]; n+=1
    if mode=='apply':
        if 'i18n.dart' not in s:
            imp="import 'core/i18n.dart';" if f=='lib/admin_main.dart' else ("import 'i18n.dart';" if f.startswith('lib/core/') else "import '../core/i18n.dart';")
            m=list(re.finditer(r"^import .*;$",s,re.M)); s=(s[:m[-1].end()]+"\n"+imp+s[m[-1].end():]) if m else (imp+"\n\n"+s)
        open(f,'w',encoding='utf-8').write(s); print(f,'replaced',n,file=sys.stderr)
seen=[]
for k in reversed(missing):
    if k not in seen: seen.append(k)
print(json.dumps(seen,ensure_ascii=False,indent=0))
