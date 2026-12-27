// Conservative plan-view collision raster for the exterior slice.
// Units are metres in the original, locally re-centred model.
#include <cmath>
#include <algorithm>
using namespace std;
struct V {float x,y,z;};
extern "C" void rast(int n,V* tri, float *field,int nx,int nz,float scale,float ylimit) {
 for(int i=0;i<n;i++){
 V a=tri[i*3],b=tri[i*3+1],c=tri[i*3+2];
 if(min({a.y,b.y,c.y})>ylimit || max({a.y,b.y,c.y})<-1.6)continue;
 for(auto p:{&a,&b,&c}){p->x=p->x*scale+nx/2;p->z=p->z*scale+nz/2;}
 int l=max(0,int(floor(min({a.x,b.x,c.x})))),r=min(nx-1,int(ceil(max({a.x,b.x,c.x}))));
 int u=max(0,int(floor(min({a.z,b.z,c.z})))),v=min(nz-1,int(ceil(max({a.z,b.z,c.z}))));
 if(r<l||v<u)continue;
 float X=b.x-a.x,Z=b.z-a.z,H=b.y-a.y,xx=c.x-a.x,zz=c.z-a.z,hh=c.y-a.y;
 float d=X*zz-xx*Z;
 if(fabs(d)>.00001){
 for(int z=u;z<=v;z++)for(int x=l;x<=r;x++){
 float u1=((x-a.x)*zz-(z-a.z)*xx)/d,v1=((z-a.z)*X-(x-a.x)*Z)/d;
 if(u1<-.00001f||v1<-.00001f||u1+v1>1.00001f)continue;
 float h=a.y+H*u1+hh*v1;
 if(h<=ylimit)field[z*nx+x]=max(h,field[z*nx+x]);}}
 if(fabs(d)<0.005 || max({abs(H),abs(hh)})>0.26f){
 for(int j=0;j<3;j++){
 V A=j==0?a:j==1?b:c,B=j==0?b:j==1?c:a;
 int m=min(5000,int(ceil(max(abs(A.x-B.x),abs(A.z-B.z))*1.5f))+1);
 for(int k=0;k<=m;k++){
 float s=k/float(m);int x=int(round(A.x+(B.x-A.x)*s)),z=int(round(A.z+(B.z-A.z)*s));float h=A.y+(B.y-A.y)*s;
 if(x>=0&&z>=0&&x<nx&&z<nz&&h<=ylimit)field[z*nx+x]=max(h,field[z*nx+x]);
 }}}
 }
}
extern "C" void projection(int n,const V* verts,const float *colors,float *field,int nx,int ny,float scale, int side) {
 // shade simple vertical proxy relief for ground reflections
 for(int i=0;i<n;i++){
 V a=verts[i*3],b=verts[i*3+1],c=verts[i*3+2];
 for(auto p:{&a,&b,&c}){
  if(side>=2)swap(p->x,p->z);
  p->x=p->x*scale+nx/2;p->y=p->y*scale;
  p->z*=(side%2==1)?1:-1;
 }
 if(min({a.z,b.z,c.z})<((side<2)?48:34))continue;
 int l=max(0,int(floor(min({a.x,b.x,c.x})))),r=min(nx-1,int(ceil(max({a.x,b.x,c.x}))));
 int u=max(0,int(floor(min({a.y,b.y,c.y})))),v=min(ny-1,int(ceil(max({a.y,b.y,c.y}))));
 if(r<l||v<u)continue;
 float X=b.x-a.x,Y=b.y-a.y,H=b.z-a.z,xx=c.x-a.x,yy=c.y-a.y,hh=c.z-a.z;
 float d=X*yy-xx*Y;
 if(fabs(d)>.00001){
 for(int y=u;y<=v;y++)for(int x=l;x<=r;x++){
 float u1=((x-a.x)*yy-(y-a.y)*xx)/d,v1=((y-a.y)*X-(x-a.x)*Y)/d;
 if(u1<-.00001f||v1<-.00001f||u1+v1>1.00001f)continue;
 float h=a.z+H*u1+hh*v1;
 float* target=field+(y*nx+x)*4;
 if(target[3]==0||h<target[3]){for(int j=0;j<3;j++)target[j]=colors[i*3+j];target[3]=h;}
 }}
 }
}
