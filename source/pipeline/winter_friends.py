"""Bake seven original articulated characters and the seated classroom outfit."""
from sculpt import *
import others
from portrait import accessory
from locks import hair
from features import head,cervical
from winter_clothes import clothes
def avatar(i):
 random.seed(934+i)
 who=0 if i==7 else i
 trim,style=(others.accessory,others.hair) if who in others.SUPPORT else (accessory,hair)
 save('winter'+str(i),clothes(i)+[head(who),trim(who)]+style(who)+[cervical(who)])
if __name__=='__main__':
 for i in range(8):avatar(i)
