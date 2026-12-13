/for(auto const& \[d,c,X\]:fibres){/a\     if(d==8)continue;
s/for(int x:X)if(E.index\[x\]){pairs.push_back(E.index\[x\]);levels\[f(x)\]++;}/for(int u:X){int x=mod(SCALE*u+SHIFT); if(E.index[x]){pairs.push_back(E.index[x]);levels[f(x)]++;}}/
s/bool triple=d%3==0,special=!triple.*;/bool triple=false;/
s/(triple?"triple":special?"special":"plain")/(SCALE==1?"shift":"scale")/
