# analyzer의 const 오류 줄에서 T.s 앞의 가장 가까운 const를 지운다(반복 실행).
import subprocess,re,sys
for _ in range(12):
    out=subprocess.run(['flutter','analyze','lib'],capture_output=True,text=True).stdout
    errs=re.findall(r"error • .*? • (lib/\S+):(\d+):(\d+) • (const_\w+|non_constant_\w+|invalid_constant)",out)
    if not errs: break
    done=set()
    for f,l,c,_k in errs:
        if (f,l) in done: continue
        done.add((f,l)); L=open(f,encoding='utf-8').read().split('\n'); li=int(l)-1; col=int(c)-1
        for j in range(li,max(li-12,-1),-1):
            seg=L[j][:col] if j==li else L[j]
            k=seg.rfind('const ')
            if k>=0:
                L[j]=L[j][:k]+L[j][k+6:]; break
        open(f,'w',encoding='utf-8').write('\n'.join(L))
out=subprocess.run(['flutter','analyze','lib','test'],capture_output=True,text=True).stdout
print('\n'.join(x for x in out.split('\n') if 'error' in x or 'warning' in x) or 'analyze clean')
