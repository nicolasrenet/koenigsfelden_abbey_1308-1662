# From GT files to aligned transcriptions
#

.DEFAULT: all
.PRECIOUS: %.htr.gt.merged.json

PYTHONPATH = ${HOME}/graz/htr/vre/ddpa_htr
CHLAT = ${HOME}/graz/htr/ch-lat

all_htr_exp := $(addprefix 4.didip_parallel/labels_expanded/, $(notdir $(shell ls 3.didip_aligned/*.htr.gt.json)))
all_htr_abr := $(addprefix 4.didip_parallel/labels_abbreviated/, $(notdir $(shell ls 3.didip_aligned/*.htr.gt.json)))
all_htr_parallel := $(patsubst %.htr.gt.json, %.tsv, $(addprefix didip_parallel/plain_parallel/, $(notdir $(shell ls 3.didip_aligned/*.htr.gt.json))))


all: htr_exp htr_abr htr_parallel

htr_exp: $(all_htr_exp)

htr_abr: $(all_htr_abr)

htr_parallel: $(all_htr_parallel)

clean:
	rm -f 4.didip_parallel/labels_abbreviated/*.htr.gt.json
	rm -f 4.didip_parallel/labels_expanded/*.htr.gt.json
	rm -f 4.didip_parallel/plain_parallel/*.tsv

4.didip_parallel/labels_expanded/%.htr.gt.json: 3.didip_aligned/%.htr.gt.json 
	${CHLAT}/bin/compile_transcription.py --expand --standard_output $< > $@
	
4.didip_parallel/labels_abbreviated/%.htr.gt.json: 3.didip_aligned/%.htr.gt.json
	${CHLAT}/bin/compile_transcription.py --abbreviate --standard_output $< > $@

4.didip_parallel/plain_parallel/%.tsv: 3.didip_aligned/%.htr.gt.json
	${CHLAT}/bin/compile_transcription.py --parallel $< > $@





