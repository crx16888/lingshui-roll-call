// Multi-direction routing for a fictional game level. The raster is generated
// exclusively from the simplified meshes and obstacle approximations in roam.py.
#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <vector>
extern "C" int approach(int size, int destination, const uint16_t* field, const uint8_t* penalty, uint8_t* directions){
 const int offsets[8]={1,size+1,size,size-1,-1,-size-1,-size,1-size};
 std::vector<int> best(size*size,1<<28), bins[256];
 if (field[destination]>=32768) return 0;
 best[destination]=0;
 int frontier=1, visited=0;
 bins[0].push_back(destination);
 for(int tick=0;frontier;tick++){
  auto& next=bins[tick%256];
  for(int i:next){
   --frontier;
   if(best[i]!=tick) continue;
   ++visited;
   for(int k=0;k<8;k++){
    int adj=i+offsets[k];
    if (field[adj]>=32768 || best[adj]<=tick+9) continue;
    if(k%2 && (field[i+offsets[k-1]]>=32768 || field[i+offsets[(k+1)%8]]>=32768))continue;
    int cost=tick+(k%2?14:10)+penalty[adj]+std::min(75,std::abs(field[adj]-field[i])/5);
    if(cost>=best[adj])continue;
    best[adj]=cost;
    directions[adj]=(k+4)%8;
    bins[cost%256].push_back(adj);
    frontier++;
   }
  }
  next.clear();
 }
 return visited;
}

