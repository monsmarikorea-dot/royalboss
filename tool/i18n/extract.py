import re,sys,json
# Dart 작은따옴표 문자열(한글 포함)을 찾아 T.s 템플릿으로 바꿀 후보를 만든다.
PRE=re.compile(r"(out\(|b\.writeln\(|b\.write\(|\.add\(|\? |: |return |=> |say\()$")
def lit_end(s,i):
    # s[i]=="'" ; return index after closing quote, handling \ and ${...} nesting
    j=i+1
    while j<len(s):
        c=s[j]
        if c=='\\': j+=2; continue
        if c=='$' and j+1<len(s) and s[j+1]=='{':
            d=1; j+=2
            while j<len(s) and d:
                if s[j]=='{': d+=1
                elif s[j]=='}': d-=1
                elif s[j]=="'":
                    j=lit_end(s,j)-1
                j+=1
            continue
        if c=="'": return j+1
        if c=='\n': return -1
        j+=1
    return -1
def convert(body):
    # body without quotes -> (template, args) or None
    out=[];args=[];j=0
    while j<len(body):
        c=body[j]
        if c=='\\': out.append(body[j:j+2]); j+=2; continue
        if c=='$':
            if body[j+1]=='{':
                d=1;k=j+2
                while d:
                    if body[k]=='{': d+=1
                    elif body[k]=='}': d-=1
                    k+=1
                expr=body[j+2:k-1]; j=k
            else:
                m=re.match(r"[A-Za-z_][A-Za-z0-9_]*",body[j+1:]); expr=m.group(0); j+=1+len(expr)
            if expr in args: n=args.index(expr)
            else: args.append(expr); n=len(args)-1
            out.append('{%d}'%n); continue
        out.append(c); j+=1
    return ''.join(out),args
def scan(path,skip=()):
    s=open(path,encoding='utf-8').read(); res=[]; i=0
    while True:
        i=s.find("'",i)
        if i<0: break
        e=lit_end(s,i)
        if e<0: i+=1; continue
        body=s[i+1:e-1]
        ls=s.rfind('\n',0,i)+1; le=s.find('\n',i); line=s[ls:le]
        if re.search('[가-힣]',body) and PRE.search(s[max(0,i-12):i]) and not s[max(0,i-2):i]=="r" \
           and 'RegExp(' not in s[ls:i] and '.contains(' not in s[max(0,i-14):i] and not line.lstrip().startswith('//') and "T.s(" not in s[max(0,i-4):i]:
            if len(convert(body)[1])>9 or any(k in line for k in skip): i=e; continue
            res.append((i,e,body))
        i=e
    return s,res
if __name__=='__main__':
    path=sys.argv[1]; s,res=scan(path)
    for i,e,body in res:
        t,a=convert(body); print(s.count('\n',0,i)+1, json.dumps(t,ensure_ascii=False), a)
