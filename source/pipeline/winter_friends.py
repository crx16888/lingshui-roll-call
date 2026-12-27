"""Bake the five original articulated characters for the game."""
from sculpt import *
from portrait import head,hair,accessory
from winter_clothes import clothes
def avatar(i):
 random.seed(934+i)
 save('winter'+str(i),clothes(i)+[head(i),accessory(i)]+hair(i))
if __name__=='__main__':
 for i in range(5):avatar(i)
