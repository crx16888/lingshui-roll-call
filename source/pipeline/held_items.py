"""Rebuild the winter first-person props and their grip poses.
Run from the project with the same NumPy/SciPy environment as sculpt.py.
Mesh coordinates are metres, facing the player along +Z.  Rig placement,
articulation, captions and photographic insert are in game/winter/hold.gd.
"""
from sculpt import Shape,save,tint,unit,frame,pi,sin,cos
import numpy as np
from random import uniform as rand,choice,seed
seed(10643)
INK='162129:4'
KNIT='344452:4'
LEATHER='465969:4'
STITCH='919991:4'
CUFF='4b5c67:3'
CLOTH='2c434e:3'
JACKET='46606b:3'
CORD='e08143:3'
BRASS='b5884f:1'
METAL='7c8990:1'
PARCH='f2ddaf:7'

def gauntlet(g,p):
    # Cuff and wrist, a single soft section with piping and quilted seams.
    p=np.array(p)
    a=unit(np.array((.488,-.799,.313)))
    axis=frame(a)
    def point(d,dx=0,dy=0):return p+axis@np.array([dx,dy,d])
    g.lathe([(-.011,.030,.025),(.003,.032,.026),(.034,.038,.029),(.074,.036,.028),(.094,.034,.029)],KNIT,p,a,n=18,shape=.90)
    for i in range(7):
        z=.014+i*.003
        g.lathe([(z,.036,.027),(z+.001,.0364,.0285),(z+.002,.036,.027)],LEATHER if i in (1,6) else INK,p,a,n=18)
    g.lathe([(.032,.032,.031),(.039,.041,.038),(.045,.043,.041),(.073,.048,.043),(.078,.047,.039),(.080,.052,.047),(.106,.059,.054),(.114,.065,.055),(.134,.062,.055),(.142,.057,.054),(.15,.065,.061),(.182,.070,.064),(.22,.067,.061),(.257,.076,.068),(.40,.079,.072)],JACKET,p,a,n=20,shape=.87,jitter=.018)
    for z,r,c,w in [(.04,.042,INK,.003),(.051,.045,CUFF,.011),(.056,.046,CORD,.004),(.077,.051,CLOTH,.008),(.108,.064,CLOTH,.004),(.136,.064,CUFF,.007),(.186,.071,CLOTH,.009)]:
        g.lathe([(z-w*.57,r*.923,r*.868),(z-w*.41,r,r*.923),(z+w*.4,r,r*.923),(z+w*.5,r*.95,r*.899)],c,p,a,n=18,shape=.861)
    # A sewn reflective pull-tab and two rows of bartack stitches.
    b=unit(np.cross(a,[0,0,1]))
    v=unit(np.cross(b,a))
    for k in [-1,1]:
        for j in range(6):
            z=.049+.0036*j
            q=p+a*z+v*(.0405+(z-.049)*.114)+b*(.0069*k)
            g.tube(q,q+a*.0017,.00038,STITCH,n=5)
    g.ball(p+a*.067+v*.044,(.007,.009,.0026),BRASS,n=12,rings=5,rot=(0,14,23))
    g.ball(p+a*.067+v*.046,(.005,.006,.0018),INK,n=10,rings=4,rot=(0,14,23))

def finger(g,pts,w,c=KNIT):
    # Compact articulated finger with separate fold lines and grippy fingertip.
    for a,b,r0,r1 in zip(pts,pts[1:],w,w[1:]):
        g.tube(a,b,r0,c,r1,n=11)
    for i,(p,r) in enumerate(zip(pts,w)):
        g.ball(p,r*1.01,c if i!=len(w)-1 else LEATHER,n=11,rings=7,shape=.93)
    for i in range(1,len(pts)-1):
        p=np.array(pts[i]);u=unit(np.array(pts[i+1])-p)
        g.tube(p+u*.0028,p+u*.0041,w[i]*1.015,INK,n=11)

def grasp(kind,r,h,f):
    # r is the half-width of the object, h the top knuckle and f its depth.
    g=Shape(kind+'_grip')
    y=h-.038
    thumb=Shape(kind+'_thumb') if kind=='recorder' else g
    gauntlet(g,(r+.031,y-.032,.017))
    g.ball((r+.024,y-.004,0),(.029,.049,.038),KNIT,n=18,rings=11,rot=(-7,12,18),shape=.82)
    g.ball((r+.026,y-.014,.017),(.023,.033,.029),LEATHER,n=14,rings=9,rot=(-7,18,25),shape=.86)
    g.ball((r+.041,y-.005,.006),(.012,.031,.027),INK,n=14,rings=8,rot=(-8,14,17),shape=.66)
    for j in range(3):
        g.ball((r+.049,y+.008-j*.012,.003),(.0055,.0035,.014),LEATHER,n=9,rings=5,rot=(-6,18,21),shape=.76)
    thin=kind in ['paper','ticket']
    for i in range(4):
        k=h-.021*i; t=1.-max(0,i-1)*.135
        if thin:
            edge=r+.012+i*.002
            pts=[(edge+.007,k-.004,-.01),(edge-.009,k,-.022),(r-.028*t,k+.004,-.018),(r-.035*t,k+.003,-.011)]
        elif kind=='recorder':
            pts=[(r+.026,k,-.011),(r+.003,k,-f-.008),(-r+.01+i*.002,k+.003,-f-.014),(-r-.008+i*.002,k+.004,.000)]
        else:
            pts=[(r+.021,k,-.019),(r-.002,k,-f*.83),(r*.16,k+.003,-f-.012),(-r*.5*t,k+.008,-f*.943)]
            if kind=='pancake':pts[-1]=(-.013*t,k+.007,-f-.006)
        finger(g,pts,[.013*t,.0117*t,.0108*t,.0098*t])
    if thin:
        tip=[r-.014,h-.008,.013]
        change=[(r+.018,y,.02),(r+.001,y+.016,.021),tip]
    elif kind=='recorder':
        tip=[.012,-.015,.032];change=[(r+.014,y-.01,.02),(r*.8,-.022,.03),tip]
    else:
        tip=[r*(.36 if kind=="coffee" else .02),h-.004,f+.011]
        change=[(r+.024,y-.013,.012),(r+.013,y+.011,f*.86),(r*.59,y+.027,f+.01),tip]
    finger(thumb,change,[.019,.0166,.014] if len(change)==3 else [.022,.017,.015,.0134],LEATHER)
    # stitched leather fingertip pad
    th=np.array(tip);end=th+[.009,-.005,.011]
    thumb.ball(end,(.015,.010,.003),KNIT,n=15,rings=7,rot=(0,-13,-24),shape=.8)
    for i in range(3):
        thumb.tube(end+[.0008+i*.003,-.004,.002],end+[.004+i*.003,.002,.002],.00052,STITCH,n=5)
    return [g,thumb] if thumb!=g else [g]

def orange_hand():
    g=Shape('orange_grip')
    gauntlet(g,(.052,-.061,.011))
    g.ball((.03,-.047,0),(.037,.027,.046),KNIT,n=18,rings=11,rot=(-8,0,38),shape=.9)
    g.ball((.043,-.032,.013),(.021,.039,.032),LEATHER,n=13,rings=9,rot=(-10,-12,-16))
    for i in range(4):
        z=-.037+.023*i;t=1.-max(i-1,0)*.14
        pts=[(.024,-.043,z),(-.011,-.048,z),(-.036*t,-.031,z),(-.047*t,-.006-.012*i,z+.005)]
        finger(g,pts,[.012*t,.0117*t,.0117*t,.01*t])
    finger(g,[(.049,-.043,.023),(.056,-.008,.022),(.042,.011,.022),(.03,.018,.042)],[.019,.016,.015,.012],LEATHER)
    return [g]

def coffee():
    g=Shape('coffee')
    g.lathe([(-.085,.031,.031),(-.083,.034,.034),(-.078,.034,.034),(-.074,.033,.033),(.08,.047,.047),(.081,.048,.048),(.083,.0488,.0488),(.0845,.0475,.0475),(.083,.045,.045),(.051,.0425,.0425)],'fcf2d6:7',n=40)
    for lo,hi,c in [(-.042,.039,'23605e:3'),(-.043,-.036,'d4a15b:1'),(.037,.042,'e2b768:1')]:
        rad=.0411 if lo==-.042 else .0418
        g.lathe([(h,rad+.087*h,rad+.087*h) for h in (lo,hi)],c,n=40)
    # Slim gold three-arch insignia on the sleeve.
    for x in [-.011,0,.011]:
        g.box((x,.016,.041-.4*abs(x)),(.001,.016,.0012),BRASS,.0003)
    g.tube((-.011,.023,.039),(0,.029,.042),.00081,BRASS,n=7)
    g.tube((.011,.023,.039),(0,.029,.042),.00081,BRASS,n=7)
    for j in range(27):
        a=j*2*pi/27
        g.tube((.038*cos(a),-.029,.038*sin(a)),(.0428*cos(a),.031,.0428*sin(a)),.00052,'2d6e69:3',n=4)
    m=Shape('milk')
    m.tube((0,.064,0),(0,.075,0),.0454,'8a4124',n=40)
    m.tube((0,.075,0),(0,.0755,0),.0424,'c08442',n=36)
    for j in range(5):
        z=.024-j*.0088
        for side in [-1,1]:
            r=.0125*(1.-abs(j-1.)*.115)
            m.ball((r*.91*side,.0758,z),(r,.00055,.0043),'fff1c4',n=13,rings=5,rot=(0,side*24,0))
    m.tube((0,.076,.035),(0,.076,-.026),.0019,'fff3cd',.001,n=8)
    m.ball((0,.076,-.021),(.008,.00052,.009),'fff1c4',n=12,rings=5)
    return [g,m]

def sandwich(bite):
    g=Shape('bitten' if bite else 'pancake')
    xs=np.linspace(-.068,.068,58)
    # The uneven bite traverses every layer including the egg and sesame crust.
    def upper(x):
        edge=.113-.007*(abs(x)/.07)**7+.00105*cos(x*364)+.00052*sin(x*997)
        if bite and x<-.008:
            edge-=.035*min(1.,(-x-.008)*29)**.72+.002*sin(x*361)
        return edge
    def surface(x,y):
        return .0216+.001*cos(x*113-y*25)+.00056*sin(x*224+y*52)
    for j,sz in enumerate([-.023,-.018,-.009,-.003,.007,.013,.020]):
        mat=['be6b29:5','7c9339:5','e8b558:5','ffde99:5','713e22:5','88a43c:5','eab35c:5'][j]
        for i,(l,r) in enumerate(zip(xs,xs[1:])):
            left=upper(l)+.0018*sin(l*406+j*.77)
            right=upper(r)+.0018*sin(r*406+j*.77)
            front=surface(l,left) if j==6 else sz
            back=sz-.006
            a=(l,left,front);b=(r,right,front);c=(r,right,back);d=(l,left,back)
            g.raw([[a,b,c],[a,c,d]],tint(mat,rand(.85,1.12)))
            if j==6:
                g.raw([[a,(l,.018,.021),(r,.018,.021)],[a,(r,.018,.021),b]],tint(mat,rand(.91,1.03)))
            if i in (0,len(xs)-2):
                q=l if i==0 else r
                h=upper(q);g.raw([[(q,.016,back),(q,h,back),(q,h,front)],[(q,.016,back),(q,h,front),(q,.016,front)]],mat)
    g.box((0,.039,0),(.136,.066,.04),'b57b32:5',.005)
    for _ in range(174):
        x=rand(-.0645,.0645)
        y=rand(.026,upper(x)-.0016)
        g.ball((x,y,.0223),(rand(.0007,.0029),rand(.0006,.0019),.00068),choice(['874823:5','db8d37:5','ffdd81:5','e49747:5','403422:5']),n=5,rings=4,rot=(0,0,rand(-60,60)))
    for k in range(8):
        x=rand(-.059,.059)
        g.box((x,upper(x)-.001,rand(-.013,.019)),(.009,.009,.006),'c9bb57:5' if k<4 else '77903d:5',.0013,(7,4,rand(-36,36)))
    for k in range(2):
        x=.036+k*.012
        g.box((x,.112,.001),(.024,.016,.004),'ca8831:5',.0011,(5,23,12-36*k))
    return g

def envelope():
    g=Shape('sleeve')
    g.lathe([(-.091,.065,.021),(-.087,.068,.024),(-.012,.071,.027),(.019,.073,.028)],'d19f6a:7',axis='y',bevel=.006,smooth=False)
    g.box((-.001,-.086,.024),(.13,.009,.002),'b9824d:7',.0006)
    for j in range(26):
        x=-.0625+j*.005
        g.box((x,.0175,.028),(.0055,.009,.0017),'e5b581:7',.00012,(0,0,39))
    for a,b,r in [((-.063,-.086,.025),(-.041,-.052,.026),.00069),((.009,-.087,.025),(-.007,-.056,.027),.00078),((-.042,-.05,.025),(-.068,-.015,.028),.0011)]:
        g.tube(a,b,r,'bb8550:7',n=5)
    g.box((-.029,-.028,.0289),(.054,.058,.0015),'c04420:7',.00058)
    g.box((-.029,-.028,.03),(.049,.053,.00071),'ecb677:7',.0001)
    g.box((-.029,-.028,.03055),(.046,.05,.00048),'b6331b:7',.0001)
    return g

def fruit():
    g=Shape('orange')
    g.lathe([(-.038,.007,.008),(-.039,.019,.02),(-.033,.031,.028),(-.019,.042,.038),(.004,.045,.043),(.018,.041,.039),(.03,.03,.028),(.035,.017,.016),(.032,.006,.006)],'f79419:6',n=23,jitter=.026)
    for j in range(6):
        a=j*pi/3
        g.ball((.0046*cos(a),.0338,.0046*sin(a)),(.008,.0018,.0033),'777529:6',n=9,rings=5,rot=(0,-a*180/pi,6))
    g.tube((0,.032,0),(.002,.041,.0004),.0024,'66742f',.0019,n=9)
    g.ball((-.016,.04,.005),(.022,.002,.0081),'496f2a',n=13,rings=5,rot=(28,20,-3))
    g.tube((.001,.04,.001),(-.037,.042,.012),.00051,'85a148',.00021,n=6)
    return g

def recorder():
    g=Shape('recorder')
    g.box((0,0,0),(.065,.156,.028),'2d373a:1',.006)
    g.box((0,0,.014),(.061,.152,.006),'182428:1',.0029)
    g.box((0,.059,.018),(.055,.032,.008),'8f9892:1',.0031)
    # Mic perforations, recording level wheel, glass readout, raised buttons.
    for i in range(15):
        for j in range(6):
            x=-.023+i*.0032+(j%2)*.0016
            g.tube((x,.049+j*.004,.021),(x,.049+j*.004,.0224),.00126,INK,n=7)
    g.box((0,.022,.019),(.056,.035,.007),METAL,.0027)
    g.box((0,.022,.0229),(.051,.031,.0016),'193634:1',.0007)
    for j in range(27):
        g.box((-.023+j*.00175,.017,.02386),(.0009,.003+rand(.001,.012),.00067),'85e2bd:2',.00012)
    g.tube((0,-.019,.015),(0,-.019,.0215),.0151,'58615c:1',n=24)
    g.tube((0,-.019,.02),(0,-.019,.0223),.012,'16252a:1',n=20)
    g.tube((0,-.019,.021),(0,-.019,.024),.0078,'ab3024:1',n=18)
    for s in [-1,1]:
        g.box((.021*s,-.019,.018),(.009,.014,.0042),'485356:1',.0014)
        g.box((.021*s,-.019,.0205),(.006,.0012,.001),'ccd0ae',.00022)
        g.tube((s*.023,-.067,.016),(s*.023,-.067,.018),.0024,METAL,n=12)
    g.tube((-.031,.016,0),(-.036,.016,0),.0102,METAL,n=18)
    for j in range(32):
        a=j*2*pi/32; u=.016+.0103*cos(a);v=.0103*sin(a)
        g.tube((-.031,u,v),(-.036,u,v),.00054,INK,n=5)
    for j in range(4):
        g.box((0,-.048+j*.0035,.0175),(.036,.0014,.0011),INK,.00026)
    led=Shape('led')
    led.tube((.019,.041,.018),(.019,.041,.024),.0024,'ff3318:2',n=16)
    return [g,led]
def paper():
    g=Shape('card')
    g.box((0,0,0),(.171,.113,.001),'ece4cb:7',.00037)
    for j in range(7):
        g.box((0,.025-j*.0118,.00061),(.162,.00042,.00018),'a6bfc1:7')
        g.box((0,.025-j*.0118,-.00061),(.162,.00042,.00018),'a6bfc1:7')
    for side in [-1,1]:
        g.box((-.071,0,.00068*side),(.00044,.11,.00016),'bf563e:7')
        g.box((-.073,0,.00068*side),(.00022,.11,.00016),'cf725d:7')
    g.box((.051,.052,.00076),(.027,.015,.00029),'c4412a:7',.0001)
    for j in range(6):
        g.tube((-.08,.04-j*.016,-.00077),(-.08,.04-j*.016,.00077),.0019,'374445:7',n=10)
    # Front board: a freehand curve and equal endpoint levels on the back.
    for j in range(19):
        def f(k):return (-.052+.004*k,.005+.00014*(k-9.5)**2,-.0011)
        g.tube(f(j),f(j+1),.00056,'405464:7',n=6)
    for j in range(11):
        g.tube((-.052+j*.007,.0174,-.001),(-.049+j*.007,.0174,-.001),.00035,'b53823:7',n=6)
    g.tube((-.021,.005,-.001),(-.006,.005,-.001),.00067,'b53823:7',n=6)
    # Quarter of an autumn ginkgo tucked behind the card.
    g.box((.029,.055,.00091),(.0022,.015,.00057),'907336',.00018,(0,0,-8))
    for j in range(9):
        a=(j-4)*.228
        g.tube((.029,.058,.0008),(.029+.014*sin(a),.058+.013*cos(a),.0008),.001,'d39a31',.0028,n=6)
    t=Shape('ticket')
    t.box((0,0,0),(.103,.155,.001),'fff5d8:7',.0003)
    for i in range(24):
        for s in [-1,1]:t.box((-.0474+.0041*i,.0774*s,0),(.0035,.0033,.0008),'fff5d8:7',.0001,(0,0,45))
    for j in range(29):
        x=-.046+j*.00323
        t.box((x,-.018,.00061),(.0017,.00039,.00018),'484334:7')
        t.box((x,.040,.00061),(.0017,.00039,.00018),'484334:7')
        t.box((x,-.058,.00067),(rand(.00043,.0026),.013,.00022),'363833:7')
    t.box((0,.0381,.0006),(.094,.00081,.00019),'935132:7')
    p=Shape('print')
    p.box((0,0,0),(.169,.123,.002),'e1d6bf:7',.00065)
    p.box((0,.007,.00108),(.1575,.09,.00041),'5d554d:7',.00016)
    for i in range(11):
        p.box((rand(-.068,.068),rand(-.058,-.048),.00119),(.002,.00036,.00021),'c8bb9b:7',rot=(0,0,rand(-20,20)))
    return [g,t,p]
def build():
    parts=[sandwich(False),sandwich(True),envelope(),fruit(),*paper(),*coffee(),*recorder()]
    for k,r,h,d in [('pancake',.066,.003,.029),('coffee',.041,.018,.041),('recorder',.033,.003,.016),('paper',.081,.005,.004),('ticket',.05,.005,.004)]:
        parts+=grasp(k,r,h,d)
    parts+=orange_hand()
    save('held_items',parts)
if __name__=='__main__':build()
