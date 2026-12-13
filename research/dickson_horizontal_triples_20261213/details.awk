BEGIN{FS=OFS=","}
NR==1{next}
$6=="triple"{
 for(m=2;m<=4;m++){
   i=$1 OFS $4 OFS m
   n[i]++; base[i]+=$(8+m)*100/($3-1)
   for(j=0;j<24;j++){
     control[i]+=$(11+m+3*j)*100/($3-1)/24
     matched[i]+=$(83+m+3*j)*100/($3-1)/24
   }
 }
}
END{
 for(i in n)print i,n[i],base[i]/n[i],(base[i]-control[i])/n[i],(base[i]-matched[i])/n[i]
}
