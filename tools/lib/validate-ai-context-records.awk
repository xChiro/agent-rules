BEGIN { FS="\t" }
{
  count++
  id_count[$1]++
  feature[$1]=$2
  current_count[$2]+=($3 != "superseded")
  status[$1]=$3
  supersedes[$1]=$5
  superseded_by[$1]=$6
}
END {
  if (!count) print "snapshot convention exists but contains no snapshots"
  for (id in id_count)
    if (id_count[id] > 1) print "duplicate snapshot ID: " id
  for (feature_id in current_count)
    if (current_count[feature_id] > 1)
      print "feature has multiple current snapshots: " feature_id
  for (id in feature) {
    old=supersedes[id]
    if (old != "none" && (!(old in feature) || feature[old] != feature[id] ||
        status[old] != "superseded" || superseded_by[old] != id))
      print id " has no reciprocal valid supersedes link to " old
    newer=superseded_by[id]
    if (newer != "none" && (!(newer in feature) || feature[newer] != feature[id] ||
        supersedes[newer] != id))
      print id " has no reciprocal valid superseded_by link to " newer
  }
}
