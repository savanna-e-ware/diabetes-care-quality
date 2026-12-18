#!/bin/bash
# Rebuild the synthetic data (needs Java 17+ and synthea-with-dependencies.jar from the
# Synthea GitHub releases page in this folder). Takes a few minutes.
set -e
OPTS="--exporter.csv.export=true --exporter.csv.append_mode=true --exporter.fhir.export=false --exporter.hospital.fhir.export=false --exporter.practitioner.fhir.export=false"

# 1. General population: 10 x 100 living Massachusetts patients
for s in 1 2 3 4 5 6 7 8 9 10; do
  java -Xmx1g -jar synthea-with-dependencies.jar -s $s -cs $s -p 100 Massachusetts \
    --exporter.baseDirectory=./out_general/ $OPTS
done

# 2. Diabetes enrichment: 9 x 30 adults aged 30-75, kept only if they have type 2 diabetes
for s in 101 102 103 104 105 106 107 108 109; do
  java -Xmx1500m -jar synthea-with-dependencies.jar -s $s -cs $s -p 30 -a 30-75 -k keep_t2d.json Massachusetts \
    --exporter.baseDirectory=./out_enrichment/ $OPTS
done

# 3. Generate 1 patient without append mode to get the header rows, then
#    prepend each header to the matching CSV and copy the files to
#    ../data/raw/general/ and ../data/raw/diabetes_enrichment/
java -jar synthea-with-dependencies.jar -s 999 -p 1 Massachusetts --exporter.baseDirectory=./out_headers/ --exporter.csv.export=true
for f in out_headers/csv/*.csv; do
  name=$(basename "$f")
  { head -1 "$f"; cat "out_general/csv/$name"; }    > "../data/raw/general/$name"
  { head -1 "$f"; cat "out_enrichment/csv/$name"; } > "../data/raw/diabetes_enrichment/$name"
done
echo "Done. Now run: python load_raw.py && dbt build"
