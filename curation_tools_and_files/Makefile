# From GT files to aligned transcriptions
#
# This Makefile allows to generate all files that do not require a manual step or review
#
# 1. Since not some early stages (s.a. initial line segmentation) may not result in an output file, by
#   the nature of the data at hand (no relevant region, no lines detected, etc.), the set of target is
#   not well-defined; the image links stored in $(DIDIP_ALIGNED) are an imperfect stand-in for the valid targets.
# 2. Almost all operations run much faster if the script is called on a series of files (line segmentation, line
#    dilation, alignment), instead of being called repeatedly on single files.
# 3. Accordingly, use this makefile for punctual updating of existing targets, to account for changes 
#    in the prerequisites; for processing large sets of files, use the building script instead.
#

SHELL=/bin/bash

.ONESHELL:

LINEAPP = $(HOME)/graz/htr/vre/ddpa_lines_ng
HTRAPP = $(HOME)/graz/htr/vre/ddpa_htr
CHLAT = $(HOME)/graz/htr/ch-lat

ROOT := $(abspath .)
XML_UR := 0.collated_xml
XML_SRC := 1.collated_xml_recto
DIDIP_SRC := 2.didip
DIDIP_ALIGNED := 3.didip_aligned
DIDIP_PARALLEL := 4.didip_parallel

.DEFAULT: all
.SECONDARY: $(DIDIP_SRC)/%.lines.dilated.json $(DIDIP_SRC)/%.lines.pred.json $(DIDIP_ALIGNED)/%.htr.gt.json
.PHONY: htr_parallel_all htr_aligned_all seg_dilated_all seg_all clean_all clean_htr_aligned clean_seg clean_seg_dilated clean_htr_parallel

############
# Phony targets for processing files at scale
#
clean_all: clean_htr_aligned clean_seg clean_seg_dilated clean_htr_parallel

clean_htr_aligned:
	rm -f $(DIDIP_ALIGNED)/.sentinel
clean_seg_dilated:
	rm -f $(DIDIP_SRC)/.dilated.sentinel
clean_seg:
	rm -f $(DIDIP_SRC)/.segmented.sentinel
clean_htr_parallel:
	rm -f $(DIDIP_PARALLEL)/*.{abr,exp}.gt.json $(DIDIP_PARALLEL)/{plain_parallel,labels_expanded,labels_abbreviated}/{.*,*} 

all: htr_parallel_all

htr_parallel_all: htr_aligned_all 
	$(CHLAT)/bin/compile_transcription.py --overwrite_existing --abbreviate --expand --parallel --output_dir $(DIDIP_PARALLEL) *.htr.gt.json ;
	for htr in $(wildcard $(DIDIP_ALIGNED)/*.htr.gt.json) ; do \
		input_basename=$$(basename $${htr})
		abbreviated_intermediate=$(addprefix $(DIDIP_PARALLEL)/, $${input_basename%.gt.json}.abr.gt.json); \
		expanded_intermediate=$(addprefix $(DIDIP_PARALLEL)/, $${input_basename%.gt.json}.exp.gt.json); \
		abbreviated_final=$(addprefix $(DIDIP_PARALLEL)/labels_abbreviated/, $${input_basename}); \
		expanded_final=$(addprefix $(DIDIP_PARALLEL)/labels_expanded/, $${input_basename}); \
		parallel_intermediate=$(addprefix $(DIDIP_PARALLEL)/, $${input_basename%.htr.gt.json}.tsv); \
		test -f $${abbreviated_intermediate} && mv $${abbreviated_intermediate} $${abbreviated_final}; \
		test -f $${expanded_intermediate} && mv $${expanded_intermediate} $${expanded_final}; \
		test -f $${parallel_intermediate} && mv $${parallel_intermediate} $(DIDIP_PARALLEL)/plain_parallel; 
	done; \
	for htr in $(DIDIP_PARALLEL)/labels_expanded/*.htr.gt.json ; do \
		htr_name=$$(basename $${htr}); \
		img_link=$(DIDIP_PARALLEL)/img/$${htr_name%.htr.gt.json}.img.jpg ; \
		img_target=$(XML_UR)/$${htr_name%.htr.gt.json}.jpg ; \
		test -f $${img_target} && rm -f $${img_target}
		ln $${img_target} $${img_link}
	done


htr_aligned_all: seg_dilated_all
	if [[ ! -f "$(DIDIP_ALIGNED)/.sentinel" ]]; then \
		PYTHONPATH=$(LINEAPP) $(LINEAPP)/bin/ddp_align_seg_htr.py --segfile_paths $(DIDIP_SRC)/*.lines.dilated.json --htr_suffix .json --segfile_suffix .lines.dilated.json --output_suffix .htr.gt.json --output_dir $(DIDIP_ALIGNED) --overwrite_existing 1 --out auto --ignore_no_line_output 1 ; \
		touch $(DIDIP_ALIGNED)/.sentinel; \
	fi
	

seg_dilated_all: seg_all
	if [[ ! -f "$(DIDIP_SRC)/.dilated.sentinel" ]] ; then \
		PYTHONPATH=$(LINEAPP) $(LINEAPP)/bin/json_to_json.py --dilate_polygons 1 --input_suffix .lines.pred.json --comment "Dilated polygons from DiDip-inferred baseline." --file_paths $(DIDIP_SRC)/*.lines.pred.json --out auto --output_suffix .lines.dilated.json ; \
		touch $(DIDIP_SRC)/.dilated.sentinel ; \
	fi

seg_all:
	if [[ ! -f "$(DIDIP_SRC)/.segmented.sentinel" ]] ; then \
		PYTHONPATH=$(LINEAPP) $(LINEAPP)/bin/ddp_line_detect.py --img_paths $(DIDIP_SRC)/*.jpg --img_suffix .jpg --layout_suffix .layout.fixed.json --dilate_polygons 0 --device gpu ; \
		touch $(DIDIP_SRC)/.segmented.sentinel; \
	fi



############ 
# Targets and recipes for punctual updates, with $(DIDIP_ALIGNED) as the folder of reference:
# the images it contains are a subset of $(DIDIP_SRC); each is associated with a valid HTR+seg
# alignment.

ALL_VALID_IMG := $(basename $(notdir $(shell DIDIP_ALIGNED=$DIDIP_ALIGNED ls ${DIDIP_ALIGNED}/*.jpg)))

aligned_files := $(addsuffix .htr.gt.json, $(addprefix $(DIDIP_ALIGNED)/, $(ALL_VALID_IMG)))
htr_exp_files := $(addsuffix .htr.gt.json, $(addprefix $(DIDIP_PARALLEL)/labels_expanded/, $(ALL_VALID_IMG)))
htr_abr_files := $(addsuffix .htr.gt.json, $(addprefix $(DIDIP_PARALLEL)/labels_abbreviated/, $(ALL_VALID_IMG))) 
htr_parallel_files := $(addsuffix .tsv, $(addprefix $(DIDIP_PARALLEL)/plain_parallel/, $(ALL_VALID_IMG))) 

test:
	echo $(addsuffix .htr.gt.json, $(basename abc.jpg))
	echo $(aligned_files)


parallel: htr_exp htr_abr htr_parallel

htr_aligned: $(aligned_files)

htr_exp: $(htr_exp_files)

htr_abr: $(htr_abr_files)

htr_parallel: $(htr_parallel_files)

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
	test -L ${LINK} && rm ${LINK}
	ln -sr ${TARGET} ${LINK}

$(DIDIP_PARALLEL)/plain_parallel/%.tsv: $(DIDIP_ALIGNED)/%.htr.gt.json
	${CHLAT}/bin/compile_transcription.py --standard_output --parallel $< > $@




