BEGIN {FS="\\|"}
function abs(x){return x<0?-x:x}
/^\| [0-9]/ {
 for(i=2;i<NF;i++) gsub(/[ `]/,"",$i)
 if ($4~/^nodal/) {
   d=$4; sub(/^.*_d/,"",d)
   nodal++; if ($7!=($4~/subgroup/?d-1:($5+1)*d-($5%2==0)) || $10!="True") bad++
   next
 }
 a=($4~/interval/?"interval":"torus")
 n[a]++; if ($9+0>0) {info[a]++; z[a]+=$10; if (abs($10)>mx[a]) mx[a]=abs($10)}
 if(abs($10)>3) {print "outlier",$2,$3,$4,$5,$10;out[a]++}
 if(($12=="NO")!=(abs($10)>3)) bad++
}
END{
 for(i=1;i<=2;i++){a=i==1?"torus":"interval"; print a,"rows",n[a],"sd>0",info[a],"mean_z",z[a]/info[a],"max_abs_z",mx[a],"outliers",out[a]+0}
 print "nodal",nodal,"errors",bad+0
 if (!nodal || bad || n["torus"]+n["interval"]!=353) exit 1
}
