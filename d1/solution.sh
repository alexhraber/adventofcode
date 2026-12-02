#!/usr/bin/env bash
set -euo pipefail

selected=$(LC_ALL=C awk '
    function cmp(a,b) {
        return c[a]!=c[b] ? c[a]-c[b] : (("x" a>"x" b)-("x" a<"x" b))
    }
    function offer(a,n,d,w, i) {
        if (k<=3) a[k]=n
        else if (d*cmp(n,a[w])>0) a[w]=n
        else return w
        if (k<3) return 1
        w=1
        for (i=2;i<=3;i++) if (d*cmp(a[i],a[w])<0) w=i
        return w
    }
    NF { c[$1]++ }
    END {
      for (n in c) { k++; t=offer(top,n,1,t); b=offer(bot,n,-1,b) }
      if (k<3) exit 1
      print top[1],top[2],top[3],bot[1],bot[2],bot[3]
    }
' < "${1:?Usage: $0 <file>}")

read -r a b c d e f <<< "$selected"
printf "%s\n" "$((a*b*c))" "$((d*e*f))"
