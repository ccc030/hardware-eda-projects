#include<bits/stdc++.h>
using namespace std;

/*
my idea:
先辨識指令
(1)P ->用Find()找出在哪個tile store in points vector
(2) 插入tile 則先一樣找出位在哪裡 
    用Ｓplit做分割 在插入 最後看垂直的部分有沒有要合併

（3）去計算tile and neighbor的數量
*/

class node{ // every tile
public:
    int idx;   //-1 means space block, others mean blocl tiles
    int x_left;
    int x_right;
    int y_top;
    int y_bottom;
    node* lb;   
    node* bl;    
    node* rt;    
    node* tr;    

    node(int i, int l, int r, int t, int b): idx(i), x_left(l), x_right(r), y_top(t), y_bottom(b), lb(nullptr), bl(nullptr), rt(nullptr), tr(nullptr){}
};

node* start = nullptr;     //start node
int block_idx, px, py, w, h; // inserted tile's position (sometimes x y are the point needed to be found))
node* current = nullptr; // store the tile where the inserted tile is located in(this tile must and only inclide the left bottom point of the inserted tile)
set<node*> tiles;  // tiles still in the layout
vector<node*> replace_tiles; // store tiles that are on the area of inserted tile(after insert -> clean)
vector<node*> check_merge;  // store thr tiles that need to check whether need to merge
// vector<node*> surrounding; // tiles surrounds inserted area
vector<tuple<int, int, int>> neighbors; //idx, block tiles, space tiles
vector<pair<int, int>> points; // store the tiles where query points are located in

int Parse(string& l){   // distinguish commands and store x, y(, w, h) in global variables
    stringstream ss(l);
    string first;
    
    ss >> first;
    // cerr << "line: " << l << endl;
    // cerr << "first: " << first << endl;
    if(first == "P"){
        ss >> px >> py;
        w = h = -1;
        // cout << "P " << x << " " << y << endl;
        return 0;
    }
    else{
        block_idx = stoi(first);
        ss >> px >> py >> w >> h;
        // cout << x << " " << y << " " << w << " " << h << endl;
        return 1;
    }
}    


node* Find(int x = px, int y = py, node* cur = start){  // find the point(x,y) in which tile ;; Also can be uesed to find the surroundings of the inserted tile(need pto adjust x, y)
    while(!(x>=cur->x_left && x<cur->x_right && y>=cur->y_bottom && y<cur->y_top) ){
        if(x < cur->x_left){
            if(cur->bl != nullptr){
                cur = cur->bl;
                continue;
            }
        }
        if(x >= cur->x_right){
            if(cur->tr != nullptr){
                cur = cur->tr;
                continue;
            }
        }
        if(y < cur->y_bottom){
            if(cur->lb != nullptr){
                cur = cur->lb;
                continue;
            }
        }
        if(y >= cur->y_top){
            if(cur->rt != nullptr){
                cur = cur->rt;
                continue;
            }
        }
        cerr << "warning: check Find() function" << endl;
        return nullptr;
    }
    return cur;
}




node* SplitV(node* tile, int x){  // x means you want to cut the tile vertically at x   
    if(x<=tile->x_left || x>=tile->x_right){  // don't need to split
        return tile;
    }

    // save the old pointers of the original tile    
    node* old_lb = tile->lb;   
    node* old_rt = tile->rt;
    node* old_bl = tile->bl;
    node* old_tr = tile->tr;

    node* new_tile = new node(-1, x, tile->x_right, tile->y_top, tile->y_bottom);   //create the right new node
    new_tile->bl = tile;       // update new tile's left
    new_tile->tr = old_tr;
    new_tile->rt = old_rt;
    tiles.insert(new_tile);
    
    node* t = old_lb;            // update new tile's bottom lb(new tiles ->)
    while(t!=nullptr && t->x_right <= x){
        t = t->tr;
    }
    new_tile->lb = t;         

    t = new_tile->lb;              // new tile's bottom(other tile-> new tile)
    while(t!=nullptr && t->x_left < new_tile->x_right){
        if(t->rt==tile && t->x_right > x){
            t->rt = new_tile;
        }
        t = t->tr;
    }

    t = new_tile->rt;                        // new_tile's top     
    while(t!=nullptr && t->x_right > x){
        if(t->lb==tile && t->x_left >= x){
            t->lb = new_tile;
        }
        t = t->bl;
    }

    
    t = old_tr;        // new tile's right
    while(t!=nullptr && t->y_top > tile->y_bottom){
        if(t->bl == tile){
            t->bl = new_tile;
        }
        t = t->lb;
    }

    //update the left tile------------------------------------ 
    tile->x_right = x;
    tile->tr = new_tile;  //old right

    t = old_rt;
    while(t!=nullptr && t->x_left >= x){ // maybe need to double check the condition about >
        t = t->bl;
    }
    tile->rt = t;       //old top
    

    
    


    return new_tile;
}



node* SplitH(node* tile, int y){   
    if(y<=tile->y_bottom || y>=tile->y_top){  // don't need to split
        return tile;
    }

    // save the old pointers of the original tile    
    node* old_lb = tile->lb;   
    node* old_rt = tile->rt;
    node* old_bl = tile->bl;
    node* old_tr = tile->tr;

    node* new_tile = new node(-1, tile->x_left, tile->x_right, tile->y_top, y);   //create the upper new node
    new_tile->lb = tile;       // update new lb
    new_tile->tr = old_tr;
    new_tile->rt = old_rt;
    tiles.insert(new_tile);
    
    node* t = old_bl;           //update new_tile bl
    while(t!=nullptr && t->y_top <= y){
        t = t->rt;
    }
    new_tile->bl = t;

    t = old_rt;                         // new_tile top(others' lb)
    while(t!=nullptr && t->x_right > tile->x_left){
        if(t->lb == tile){
            t->lb = new_tile;
        }
        t = t->bl;
    }

    t = new_tile->bl;        // new_tile left (others' rt)
    while(t!=nullptr && t->y_bottom < new_tile->y_top){
        if(t->tr==tile && t->y_top > y){
            t->tr = new_tile;
        }
        t = t->rt;
    }

    t = new_tile->tr;         // new_tile  right (others' bl)
    while(t!=nullptr && t->y_top > y){
        if(t->bl==tile && t->y_bottom >= y){
            t->bl = new_tile;
        }
        t = t->lb;
    }

    //update the lower tile------------------------------------
    tile->y_top = y;
    tile->rt = new_tile;

    t = old_tr;
    while(t!=nullptr && t->y_bottom >= y){ // maybe need to double check the condition about >
        t = t->lb;
    }
    tile->tr = t;


    
    
    
    return new_tile;

}

void Split(){
    check_merge.clear();
    replace_tiles.clear();
    
    int y = py;    
    node* t = current;
    while(y < py+h){
        t = SplitH(t, y); // return replace part
        SplitH(t, py+h); // replace part 上下done 

        node* left = t;
        t = SplitV(t, px);  // return right part
        if(t != left){
            check_merge.push_back(left);
        }

        node* right = SplitV(t, px+w);
        if(t != right){
            check_merge.push_back(right);
        }

        replace_tiles.push_back(t);

        y = t->y_top;
        if(y < py+h){
            t = Find(px, y, t);
        }

    }
}


node* UpdateSurrounding(node* tile, node* cur){  // combine two nodes(upper, lower)
    // surrounding.clear();
    
    // update all the surrounding and push them in vector
    node* t = tile->bl;
    while(t!=nullptr && t->y_bottom < tile->y_top){
        // surrounding.push_back(t);
        if(t->tr == tile)
            t->tr = cur;
        t = t->rt;
    }

    t = tile ->lb;
    while(t!=nullptr && t->x_left < tile->x_right){
        // surrounding.push_back(t);
        if(t->rt == tile)
            t->rt = cur;
        t = t->tr;
    }

    t = tile->rt;
    while(t!=nullptr && t->x_right > tile->x_left ){
        // surrounding.push_back(t);
        if(t->lb == tile)
            t->lb = cur;
        t = t->bl;
    }

    t = tile->tr;
    while(t!=nullptr && t->y_top > tile->y_bottom){
        // surrounding.push_back(t);
        if(t->bl == tile)
            t->bl = cur;
        t = t->lb;
    }

    cur->rt = tile ->rt;
    cur->tr = tile->tr;
    cur->y_top = tile->y_top;
    start = current = cur;
    tiles.erase(tile);
    delete tile;
    return cur;
}

void Insert(){
    for(auto t: replace_tiles){
        t->idx = block_idx;
    }
    current = replace_tiles[0];
    for(size_t i=1; i<replace_tiles.size(); i++){
        current = UpdateSurrounding(replace_tiles[i], current);      
    }
    replace_tiles.clear();
    start = current;
    
}


// 3. Merge space-like tiles vertically wherever possible(from ppt slides02 p93)
void Merge(){
    for(auto t: check_merge){
        if(!tiles.count(t)) continue;

        while(t->lb!=nullptr && (t->lb->idx==-1) && ((t->x_left)==(t->lb->x_left)) && ((t->x_right)==(t->lb->x_right))){
            t = UpdateSurrounding(t, t->lb);
        }
        while(t->rt!=nullptr && (t->rt->idx==-1) && ((t->x_left)==(t->rt->x_left)) && ((t->x_right)==(t->rt->x_right))){
            t = UpdateSurrounding(t->rt, t);
        }
    }
    check_merge.clear();
}

void Calculate(){  //count the neighbors
    neighbors.clear();

    for(auto tile: tiles){
        if(tile->idx==-1) continue;
        int block=0, space=0; 
        node* t = tile->bl;
        while(t!=nullptr && t->y_bottom < tile->y_top){
            if(t->idx == -1) space++;
            else block++;
            t = t->rt;
        }

        t = tile ->lb;
        while(t!=nullptr && t->x_left < tile->x_right){
            if(t->idx == -1) space++;
            else block++;
            t = t->tr;
        }

        t = tile->rt;
        while(t!=nullptr && t->x_right > tile->x_left ){
            if(t->idx == -1) space++;
            else block++;
            t = t->bl;
        }

        t = tile->tr;
        while(t!=nullptr && t->y_top > tile->y_bottom){
            if(t->idx == -1) space++;
            else block++;
            t = t->lb;
        }

        neighbors.push_back({tile->idx, block, space});
    }
    sort(neighbors.begin(), neighbors.end());
}

void Print(ofstream& out){
    out << tiles.size() << endl;
    for(auto [a, b, c]: neighbors){
        out << a << " " << b << " " << c << endl;
    }
    for(auto t: points){
        out << t.first << " " << t.second << endl;
    }

}

int main(int argc, char* argv[]){
    string infile = argv[1];
    string outfile = argv[2];
    int lw, lh; // width and height of the layout
    
    ifstream in(infile);
    ofstream out(outfile);

    in >> lw >> lh;
    start = new node(-1, 0, lw, lh, 0);
    tiles.insert(start);

    string l;         // line
    getline(in, l); // skip the line(otherwise the next getline will read the empty line)
    while(!in.eof() && getline(in, l)){
        if(Parse(l)){
            current = Find();    // find the tile that incluses the left bottom point of the inserted tile
            Split();
            Insert();
            Merge();
        }
        else{  // "P" command
            node* t = Find();
            points.push_back(make_pair(t->x_left, t->y_bottom));
        }  
    }

    
    Calculate();
    Print(out);

    in.close();
    out.close();
    return 0;
}
