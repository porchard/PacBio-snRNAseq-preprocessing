#!/usr/bin/env python
# coding: utf-8

import gzip
import logging
from Bio.SeqIO.QualityIO import FastqGeneralIterator
import argparse 

parser = argparse.ArgumentParser(description='Remove records with length = 0.', add_help = True)
parser.add_argument('fastq', help = 'Input fastq file')
args = parser.parse_args()

logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s: %(message)s')

logging.info(f'Processing fastq file {args.fastq}')
read_count = 0
drop_count = 0

with gzip.open(args.fastq, 'rt') as f:
    for read_name, seq, phred in FastqGeneralIterator(f):
        read_count += 1
        if len(phred) == 0:
            logging.info(f'Read {read_name} has length 0; dropping.')
            drop_count += 1
        else:
            print('@' + read_name)
            print(seq)
            print('+')
            print(phred)
        if read_count % 1000000 == 0:
            logging.info('Processed {:,} reads; dropped {:,}'.format(read_count, drop_count))