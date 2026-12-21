import re
KW=re.compile(r'[A-Za-z_][A-Za-z0-9_]*')
def tokens(src):
    i=0;n=len(src);out=[]
    while i<n:
        c=src[i]
        if c=='-' and src.startswith('--',i):
            if i+2<n and src[i+2]=='[':
                k=i+3;eq=0
                while k<n and src[k]=='=':eq+=1;k+=1
                if k<n and src[k]=='[':
                    close=']'+'='*eq+']';e=src.find(close,k+1);e=n if e<0 else e+len(close);i=e;continue
            e=src.find('\n',i);i=n if e<0 else e;continue
        if c in '"\'':
            j=i+1
            while j<n and src[j]!=c:
                if src[j]=='\\':j+=1
                j+=1
            i=j+1;continue
        if c=='[':
            k=i+1;eq=0
            while k<n and src[k]=='=':eq+=1;k+=1
            if k<n and src[k]=='[':
                close=']'+'='*eq+']';e=src.find(close,k+1);e=n if e<0 else e+len(close);i=e;continue
        if c.isalpha() or c=='_':
            m=KW.match(src,i)
            if i==0 or not (src[i-1].isalnum() or src[i-1]=='_'):
                out.append((m.group(),i,m.end()))
            i=m.end();continue
        i+=1
    return out

import re as _re

def transform(src):
    src = _re.sub(r'(?<![A-Za-z_0-9.])(\d[\d_]*\d|\d)(\.\d[\d_]*)?', lambda m: m.group(0).replace('_', ''), src)
    src=re.sub(r'(?m)^(\s*)([A-Za-z_][\w\.]*(?:\[[^\]\n]*\])*)\s*(\+|-|\*|/|%|\.\.)=\s*(.+)$',
               lambda m:f"{m.group(1)}{m.group(2)} = {m.group(2)} {m.group(3)} ({m.group(4)})",src)
    toks=tokens(src)
    stack=[];pending=False;cnt=0
    ins=[];rep=[]
    for word,s,e in toks:
        if word in('function','if'):
            stack.append(None)
        elif word in('for','while'):
            pending=True
        elif word=='repeat':
            cnt+=1;stack.append(('repeat',cnt,e));pending=False
            ins.append((e,' do '))
        elif word=='do':
            if pending:
                cnt+=1;stack.append(('loop',cnt,e));pending=False
                ins.append((e,' do '))
            else:
                stack.append(None)
        elif word=='end':
            x=stack.pop()
            if x and x[0]=='loop':
                ins.append((s,f' end ::__cont{x[1]}:: '))
        elif word=='until':
            x=stack.pop()
            if x and x[0]=='repeat':
                ins.append((s,f' end ::__cont{x[1]}:: '))
        elif word=='continue':
            loops=[x for x in stack if x and x[0] in('loop','repeat')]
            if loops:
                rep.append((s,e,f'goto __cont{loops[-1][1]}'))
    ops=[(p,0,t) for p,t in ins]+[(s,1,(e,t)) for s,e,t in rep]
    ops.sort(key=lambda x:(-x[0],x[1]))
    res=src
    for p,k,v in ops:
        if k==0: res=res[:p]+v+res[p:]
        else:
            e,t=v; res=res[:p]+t+res[e:]
    return res
