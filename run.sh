#!/bin/bash
set -m
nextflow run main.nf -profile docker --input test/sample.fastq.gz
