BEGIN{FS=OFS=","}
NR==1 {next}
{
 if(NF!=156){print "incomplete" > "/dev/stderr";exit 2}
 fields[$1]++;curves[$1,$2]++
 for(m=2;m<=4;m++){
  obs=$(8+m);pair=tr=0;
  for(j=0;j<24;j++){pair+=$(11+m+3*j); tr+=$(83+m+3*j)}
  pair/=24;tr/=24;
  for(filter=0;filter<=1;filter++){
    if(filter && (pair==0 || pair==($3-1)))continue
    key=$6 OFS $4 OFS m OFS (filter?"interior":"all")
    x=100/($3-1)
    n[key]++; a[key]+=x*obs; b[key]+=x*pair; c[key]+=x*tr
    prime[key,$1]++;d[key,$1]+=x*(obs-pair);e[key,$1]+=x*(obs-tr)
  }
 }
}
END{
 print "fields",length(fields),"curves",length(curves),"rows",NR-1 > "/dev/stderr"
 print "class","d","m","filter","cells","primes","mean_actual_pct","mean_random_pct","mean_triple_pct","delta_random_pp","delta_triple_pp","primes_lt_random","primes_lt_triple"
 for(k in n){
   count=less=lesst=0;trip=k~/^triple/
   for(p in fields)if(prime[k,p]>0){count++;less+=(d[k,p]<-1e-8);lesst+=(e[k,p]<-1e-8)}
   print k,n[k],count,a[k]/n[k],b[k]/n[k],(trip?c[k]/n[k]:""),(a[k]-b[k])/n[k],(trip?(a[k]-c[k])/n[k]:""),less,(trip?lesst:"")
 }
}
