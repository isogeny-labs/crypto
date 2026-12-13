BEGIN{FS=","}
NR==1{if($1!="run_id"||NF!=30)bad=1;next}
{
 t=substr($3,2)+0
 if(NF!=30 || t<1 || t>4 || $3!="t" t || $1!=$2 "-" $3 || $4!="0" || $2!~/^(formula|direct|reverse)$/ || seen[$2,t]++)bad=1
 s=0
 for(m=0;m<=24;m++){
   v=$(6+m)
   if(m>6*t){if(v!="")bad=1;continue}
   if(v!~/^[0-9]+$/ || v!=$(6+6*t-m) || (m==0 && v!=0) || (t==1 && m==3 && v!=12))bad=1
   if(((t,m) in expected) && expected[t,m]!=v)bad=1
   expected[t,m]=v
   s+=v
 }
 if($5!=s)bad=1
}
END{if(NR!=13||bad){print "INVALID";exit 1}print "AGREE"}
