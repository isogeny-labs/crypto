# Run with awk -f support.awk ../../all_sizes/rows.csv > support.svg
BEGIN{FS=","}
$1=="direct-t4" {
    print "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"960\" height=\"346\" viewBox=\"0 0 960 346\" role=\"img\" aria-labelledby=\"title desc\">"
    print "<title id=\"title\">DICKSON-ALL-SIZES-20261213 · Four blocks, 24 labels</title>"
    print "<desc id=\"desc\">Exact counts by size for direct-t4. Formula and reverse agree at every size. One complete enumeration per traversal, no sampling interval.</desc>"
    print "<rect width=\"960\" height=\"346\" fill=\"#f3f7f8\"/><g font-family=\"DejaVu Sans, sans-serif\" font-size=\"17\" fill=\"#19354c\">"
    print "<text x=\"22\" y=\"30\" font-weight=\"bold\">Distinct nonzero vectors</text>"
    print "<text x=\"935\" y=\"30\" text-anchor=\"end\" fill=\"#9d440e\" font-weight=\"bold\">119,952 at sizes 11–13</text>"
    for(i=0;i<=4;i++) {
        y=270-51*i
        printf "<path d=\"M105 %d H940\" stroke=\"#bdcfd3\"/><text x=\"93\" y=\"%d\" text-anchor=\"end\">%s</text>\n", y, y+6, i?30*i ",000":"0"
    }
    for(m=0;m<=24;m++) {
        v=$(6+m); x=115+34*m; h=204*v/120000
        color=(m>=11 && m<=13)?"#ae5019":"#08777a"
        printf "<rect x=\"%d\" y=\"%.3f\" width=\"24\" height=\"%.3f\" fill=\"%s\"><title>Size %d, %d vectors</title></rect>\n",x-12,270-h,h,color,m,v
        if(m%2==0)printf "<text x=\"%d\" y=\"295\" text-anchor=\"middle\">%d</text>\n", x, m
    }
    print "<text x=\"523\" y=\"329\" text-anchor=\"middle\">Subset size (labels selected)</text></g></svg>"
    drawn++
}
END {if(drawn!=1)exit 1}
