## Content

```
total 484
drwxrwxr-x 2 nicolas nicolas 135168 Dec 15 13:48 img
drwxrwxr-x 2 nicolas nicolas 143360 Dec 15 13:32 labels_abbreviated
drwxrwxr-x 2 nicolas nicolas 135168 Dec 15 13:32 labels_expanded
drwxrwxr-x 2 nicolas nicolas  61440 Dec 15 13:32 plain_parallel
-rw-rw-r-- 1 nicolas nicolas   1532 Dec 15 13:54 README.md
```

## Description


A curated version of Tobias Hödl dataset:

* Original metadata: https://htr-united.github.io/share.html?uri=782b1e7da
* Files: https://zenodo.org/record/5179361

The final dataset state results from the resulting operations:

+ discard pageXML files that cannot be reliably paired with an image (because the Trankscribus mapping has been lost)
+ (see below)

All scripts in https://github.com/nicolasrenet/koenigsfelden_abbey_1308-1662.git


## Journal

11.2026: DiDip-style parallel transcriptions

Big clean-up and homogenization that uses recent work on segmentation and transcription guidelines.

```bash
TOOLS=$(realpath ./curation_tools_and_files)
COLLATION=${TOOLS}/1.collation_with_abbreviated_transcription
cd ${TOOLS}/bin
./to_didip.py --verbosity 2 --output_format page --output_dir ${TOOLS}/didip  ${COLLATION}/*.xml
cd ${TOOLS}/didip
page_xml_to_json --file_paths *.xml --out auto --repair --validate --overwrite_existing
```

12.2026

+ Alignment of HTR with DiDip-generated segmentation files, with polygon dilation.
+ Generated 3 flavours of files: abbreviated and expanded image labels + parallel transcriptions (TSV)


15.2026

+ Fixed layout (=region) on all 1420 files
+ Re-run line segmentation and alignment step

