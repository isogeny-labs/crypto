BEGIN {
  FS=OFS=","
  name[7]="aligned"; name[8]="pairs"; name[9]="triples"
  print "run_id,arm,instance_id,replicate,seed,coverage,cases"
}
FNR==1 {rep=files++;next}
$1=="triple" && $4=="all" {
  if(NF!=13||$2!~/^(12|24)$/ || $3!~/^[234]$/ || seen[rep,$2,$3]++)exit 1
  id="d" $2 "-m" $3
  for(i=7;i<=9;i++)print name[i] "-" id "-r" rep,name[i],id,rep,(rep==0?20261213:20261214),$i,$5
}
END{if(files!=2 || length(seen)!=12)exit 1}
