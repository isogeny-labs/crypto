# Joint heavy contact bound

Start from #8482 at .004096. Test U≤.0064 with b∈[.0008192,.497952].
Writing c and d for the two heavy contacts to the light sites,
symmetry gives c+d≤U. Thus on c/U∈[v,w] we may use wU in
the first loop loss and (1−v)U in the second. Also the loop
denominator is at most 1−2br−2c−2d. Test the resulting coupled
bounds before subdividing the concentration parameter further.

The completed proof takes the minimum over the three vertices of
the contact triangle, so the contact variables require no extra
subdivision. See README.md for the argument and verification.
