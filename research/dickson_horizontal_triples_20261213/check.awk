BEGIN{FS=OFS=","}
NR==FNR{if(FNR>1){S[$1,$2]=$3;H[$1,$2]=$4}next}
FNR>1&&$6=="triple"{
 if($7!=3*$8 || NF!=156)exit 1
 for(m=2;m<=4;m++){
   h=H[$8,m];s=S[$8,m];if(h>$3-1)h=$3-1;if(s>$3-1)s=$3-1
   if($(8+m)>h)exit 2
   for(j=0;j<24;j++) if($(83+m+3*j)>h||$(11+m+3*j)>s)exit 3
   i=$4 OFS m;cells[i]++;strict[i]+=(h<s);tight[i]+=(h<s&&$(8+m)==h)
   above[i]+=($(8+m)==h && h<$3-1 && h>0)
 }
}
END{
 print "d,m,cells,stricter_after_cap,tight_and_stricter,positive_tight_below_cap"
 for(i in cells)print i,cells[i],strict[i],tight[i],above[i]
}
