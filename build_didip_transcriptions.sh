#!/bin/bash
# 
# NPR, 11.2026
#
# Building  parallel transcriptions out of the abbreviated labels.
#
# ! Assume that image and filenames have been fixed for inconsistencies first.
#
ROOT=$(realpath .)
WORKDIR=${ROOT}/curation_tools_and_files
RECTOS=1.collated_xml_recto
DIDIP=2.didip
PYTHONPATH=${HOME}/graz/htr/vre/ddpa_lines_ng

test -d "${WORKDIR}/${DIDIP}" || mkdir -p ${WORKDIR}/${DIDIP}

rm $(ls ${WORKDIR}/${DIDIP}/*.{jpg,xml,json} |grep -v '\.lines\.')
${WORKDIR}/bin/to_didip.py --verbosity 2 --output_format page --output_dir ${WORKDIR}/${DIDIP} $(ls ${WORKDIR}/${RECTOS}/*.xml|grep -Ev '_v(_?([0-9]+))?\.xml')

page_xml_to_json_check=$(whereis page_xml_to_json)
test -n "${page_xml_to_json_check/*:/}" || {
	echo "page_xml_to_json script not found: check that segtformats python package has been installed!"; 
	echo "Skipping PageXML → JSON conversion.";
	exit
}

# PageXML → JSON
cd ${WORKDIR}/${DIDIP}
page_xml_to_json --file_paths *.xml --out auto --repair --validate --overwrite_existing ;
# Linking images
for json in $(ls *.json| grep -v '\.lines\.'); do
	test -L ${json%.json}.jpg || ln -s ../${RECTOS}/${json%.json}.jpg
done

# Line predictions
#
# Layout (not line segmentation) has been fixed manually with following command in ch-lat:
run.sh --pred-seg-suffix .xml --charter-img-suffix .jpg --gt-seg-suffix .layout.fixed.json --mode segmentation ~/tmp/data/koenigsfelden_abbey_1308-1662/curation_tools_and_files/1.collated_xml_recto


for i in *.json; do
	layout_link=${i%.json}.layout.fixed.json
	if [[ -f "../${RECTOS}/${layout_link}" ]]; then
		test -L ${layout_link}  || ln -s ../${RECTOS}/${layout_link}
	fi
done

$PYTHONPATH/bin/ddp_line_detect.py --img_paths *.jpg --img_suffix .jpg --layout_suffix .layout.fixed.json --dilate_polygons 1 --device gpu

# Alignment
#
$PYTHONPATH/bin/align_seg_htr.py --segfile_paths *.lines.pred.json --htr_suffix .xml --segfile_suffix .lines.pred.json --output_suffix htr.gt.merged.json --ignore_no_line_output 1

