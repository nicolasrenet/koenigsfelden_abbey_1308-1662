# From GT files to aligned transcriptions
#

.DEFAULT: all
.PRECIOUS: %.htr.gt.merged.json

PYTHONPATH = ${HOME}/graz/htr/vre/ddpa_htr
CHLAT = ${HOME}/graz/htr/ch-lat

all_htr_exp := $(addprefix didip_parallel/labels_expanded/, $(shell ls *.htr.gt.json))
all_htr_abr := $(addprefix didip_parallel/labels_abbreviated/, $(shell ls *.htr.gt.json))
all_htr_parallel := $(patsubst %.htr.gt.json, %.tsv, $(addprefix didip_parallel/plain_parallel/, $(shell ls *.htr.gt.json)))


all: htr_exp htr_abr htr_parallel

htr_exp: $(all_htr_exp)

htr_abr: $(all_htr_abr)

htr_parallel: $(all_htr_parallel)

clean:
	rm -f didip_parallel/labels_abbreviated/*.htr.gt.json
	rm -f didip_parallel/labels_expanded/*.htr.gt.json
	rm -f didip_parallel/plain_parallel/*.tsv

didip_parallel/labels_expanded/%.htr.gt.json: %.htr.gt.merged.json %.htr.gt.json
	${CHLAT}/bin/compile_transcription.py --expand --standard_output $< > $@
	
didip_parallel/labels_abbreviated/%.htr.gt.json: %.htr.gt.merged.json %.htr.gt.json
	${CHLAT}/bin/compile_transcription.py --abbreviate --standard_output $< > $@

didip_parallel/plain_parallel/%.tsv: %.htr.gt.merged.json %.htr.gt.json
	${CHLAT}/bin/compile_transcription.py --parallel $< > $@


%.htr.gt.merged.json: %.lines.gt.json %.htr.gt.json
	 PYTHONPATH=${PYTHONPATH} $(PYTHONPATH)/bin/json_to_json.py --dilate_polygons 1 --inject_htr_suffix .htr.gt.json --input_suffix .lines.gt.json --file_paths $< --force 1 > $@



