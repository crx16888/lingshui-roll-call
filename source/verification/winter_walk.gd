extends "winter_choices.gd"
# Reuse the same game-flow driver. Use actual movement and collision every
# frame; reaching the scene via teleportation would hide pathfinding faults.
func cases():
 var routes=[]
 for id in 11:routes.append([id,0])
 return routes

func travel():
 if w.nav.close(w):return true
 w.nav.toggle(w)
 for i in 7200:
  g.wish=Vector2.ZERO
  g.sprint_input=false
  w.frame(1./45.)
  if w.nav.close(w):return true
  if not w.nav.follow:break
 print("JAM ",log_text(),w.nav.distance(w)," pos ",g.position3," target ",w.nav.target," hint ",w.nav.hint," path ",w.nav.path.size())
 return false
