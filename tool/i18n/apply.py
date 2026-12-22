# 화면 문자열을 T.s('한국어')로 옮기는 도구: python3 apply.py <batch.py>
import sys, json, re, os
ROOT=os.getcwd()
TABLE=os.path.join(ROOT,'lib/core/i18n_strings.dart')
def load():
    if not os.path.exists(TABLE): return {}
    src=open(TABLE,encoding='utf-8').read()
    m=re.search(r'/\*JSON\n(.*)\nJSON\*/',src,re.S)
    return json.loads(m.group(1)) if m else {}
def lit(v): return "'" + v.replace("\\","\\\\").replace("'","\\'").replace("$","\\$").replace("\n","\\n") + "'"
def save(d):
    out=["// 생성 파일: 화면 문구 번역표(한국어 → 영·일·중·독). tools 없이 직접 고쳐도 되지만",
         "// 아래 JSON 주석과 맵을 함께 맞춰야 한다. test/i18n_test.dart가 누락을 잡는다.",
         "/*JSON",json.dumps(d,ensure_ascii=False,indent=0),"JSON*/",
         "const Map<String, List<String>> kStrings = {"]
    for k,v in d.items():
        out.append("  %s: [%s],"%(lit(k),", ".join(lit(x) for x in v)))
    out.append("};\n")
    open(TABLE,'w',encoding='utf-8').write("\n".join(out))
ns={}
exec(open(sys.argv[1],encoding='utf-8').read(),ns)
d=load()
for k,v in ns['STR'].items():
    assert len(v)==4, k
    d[k]=v
save(d)
for f,pairs in ns['REP'].items():
    p=os.path.join(ROOT,f); s=open(p,encoding='utf-8').read()
    for pr in pairs:
        a,b=pr[0],pr[1]
        if len(pr)==3:
            if s.count(a)<1: raise SystemExit('MISSING in %s: %s'%(f,a))
        elif s.count(a)!=1: raise SystemExit('NOT UNIQUE (%d) in %s: %s'%(s.count(a),f,a))
        s=s.replace(a,b)
    if 'core/i18n.dart' not in s and "T." in s:
        s=s.replace("import '../app/app_state.dart';","import '../app/app_state.dart';\nimport '../core/i18n.dart';",1)
    open(p,'w',encoding='utf-8').write(s)
print('ok',len(d))
