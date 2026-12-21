import os,sys
bad=[]
for root,_,files in os.walk(os.path.join(os.path.dirname(__file__),'..','lib')):
    for f in files:
        if f.endswith('.dart'):
            p=os.path.join(root,f); n=len(open(p).readlines())
            if n>100: bad.append((p,n))
print('files over 100 lines:',bad)
sys.exit(1 if bad else 0)
