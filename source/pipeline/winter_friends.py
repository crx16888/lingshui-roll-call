"""Bake seven original articulated characters and the seated classroom outfit."""
from sculpt import *
from portrait import accessory
from locks import hair
from features import head
from winter_clothes import clothes
def avatar(i):
 random.seed(934+i)
 who=0 if i==7 else i
 save('winter'+str(i),clothes(i)+[head(who),accessory(who)]+hair(who))
if __name__=='__main__':
 for i in range(8):avatar(i)
