# From GT files to aligned transcriptions
#
# This Makefile allows to generate all files that do not require a manual step or review.
#
.ONESHELL:

LINEAPP = $(HOME)/graz/htr/vre/ddpa_lines_ng
HTRAPP = $(HOME)/graz/htr/vre/ddpa_htr
CHLAT = $(HOME)/graz/htr/ch-lat

XML_SRC := 1.collated_xml_recto
DIDIP_SRC := 2.didip
DIDIP_ALIGNED := 3.didip_aligned
DIDIP_PARALLEL := 4.didip_parallel

.DEFAULT: all
.SECONDARY: $(DIDIP_SRC)/%.lines.dilated.json $(DIDIP_SRC)/%.lines.pred.json $(DIDIP_SRC)/%.layout.fixed.json $(DIDIP_ALIGNED)/%.htr.gt.json

ALL_VALID_IMG := $(basename $(notdir $(shell DIDIP_ALIGNED=$DIDIP_ALIGNED ls ${DIDIP_ALIGNED}/*.jpg)))
all_htr_exp := $(addsuffix .htr.gt.json, $(addprefix $(DIDIP_PARALLEL)/labels_expanded/, $(ALL_VALID_IMG)))
all_htr_abr := $(addsuffix .htr.gt.json, $(addprefix $(DIDIP_PARALLEL)/labels_abbreviated/, $(ALL_VALID_IMG))) 
all_htr_parallel := $(addsuffix .tsv, $(addprefix didip_parallel/plain_parallel/, $(ALL_VALID_IMG))) 

test:
	echo $(addsuffix .htr.gt.json, $(basename abc.jpg))
	echo $(all_htr_exp)


all: htr_exp htr_abr htr_parallel

htr_exp: $(all_htr_exp)

htr_abr: $(all_htr_abr)

htr_parallel: $(all_htr_parallel)

clean:
	rm -f $(DIDIP_SRC)/*.layout.fixed.json
	rm -f $(DIDIP_SRC)/*.lines.dilated.json
	rm -f $(DIDIP_SRC)/*.lines.pred.json
	rm -f $(DIDIP_ALIGNED)/*.htr.gt.json
	rm -f $(DIDIP_PARALLEL)/labels_abbreviated/*.htr.gt.json
	rm -f $(DIDIP_PARALLEL)/labels_expanded/*.htr.gt.json
	rm -f $(DIDIP_PARALLEL)/plain_parallel/*.tsv

$(DIDIP_SRC)/%.layout.fixed.json: $(XML_SRC)/%.layout.fixed.json
	ln -rs $< $@

$(DIDIP_SRC)/%.lines.pred.json: $(DIDIP_SRC)/%.jpg $(DIDIP_SRC)/%.layout.fixed.json
	PYTHONPATH=$(LINEAPP) $(LINEAPP)/bin/ddp_line_detect.py --img_paths $< --img_suffix $(suffix $<) --layout_suffix .layout.fixed.json --dilate_polygons 0 --device gpu

$(DIDIP_SRC)/%.lines.dilated.json: $(DIDIP_SRC)/%.lines.pred.json
	PYTHONPATH=$(LINEAPP) $(LINEAPP)/bin/json_to_json.py --dilate_polygons 1 --input_suffix .lines.pred.json --comment "Dilated polygons from DiDip-inferred baseline." --file_paths $< > $@

$(DIDIP_ALIGNED)/%.htr.gt.json: $(DIDIP_SRC)/%.lines.dilated.json $(DIDIP_SRC)/%.json
	PYTHONPATH=$(LINEAPP) $(LINEAPP)/bin/ddp_align_seg_htr.py --segfile_paths $< --htr_suffix $(suffix $(filter-out $<,$^)) --segfile_suffix .lines.dilated.json --output_suffix .htr.gt.json --output_dir $(dir $@) --overwrite_existing 1 --out auto --ignore_no_line_output 1

$(DIDIP_PARALLEL)/labels_expanded/%.htr.gt.json: $(DIDIP_ALIGNED)/%.htr.gt.json 
	${CHLAT}/bin/compile_transcription.py --expand --standard_output $< > $@
	
$(DIDIP_PARALLEL)/labels_abbreviated/%.htr.gt.json: $(DIDIP_ALIGNED)/%.htr.gt.json
	${CHLAT}/bin/compile_transcription.py --abbreviate --standard_output $< > $@
	$(eval LINK=$(addprefix $(DIDIP_PARALLEL)/img/, $(patsubst %.htr.gt.json, %.img.jpg, $(notdir $(<)))))
	$(eval TARGET=$(addprefix $(DIDIP_SRC)/, $(patsubst %.htr.gt.json, %.jpg, $(notdir $(<)))))
	echo ${LINK}
	echo ${TARGET}
	test -L ${LINK} && rm ${LINK}
	ln -sr ${TARGET} ${LINK}

$(DIDIP_PARALLEL)/plain_parallel/%.tsv: $(DIDIP_ALIGNED)/%.htr.gt.json
	${CHLAT}/bin/compile_transcription.py --parallel $< > $@




