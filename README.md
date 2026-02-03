# PacBio snRNA-seq preprocessing

snRNA-seq data sequenced on the PacBio platform at the UM sequencing core arrive as unmapped BAM files. As described in [PacBio technical docs](https://www.pacb.com/wp-content/uploads/Application-note-Kinnex-single-cell-RNA-kit-for-single-cell-isoform-sequencing.pdf), each of these reads is an array of multiple (usually 16) cDNAs. This small pipeline takes the unmapped BAM files and performs the following steps:

1. Read segmentation (i.e., splitting reads into segmented reads -- "S-reads" -- that represent the cDNAs plus 10x technical sequences), using [skera](https://skera.how/).
2. BAM -> fastq conversion, using samtools.
3. Filtering of empty fastq records (should be rare), using a small python script.


## Running

The pipeline takes only the BAM files, plus the fasta file of MAS-Seq adaptors (available in `data/masseq-adapters`):

```
nextflow run -resume --bam_glob '/path/to/*.bam' --adapters /path/to/PacBio-snRNAseq-preprocessing/mas16_primers.fasta --results results /path/to/PacBio-snRNAseq-preprocessing/main.nf
```

## Output

The results directory will have three subdirectories:

1. `segment` (output of read segmentation)
2. `fastq` (fastq files of S-reads)
3. `filtered-fastq` (fastq files with empty fastq records filtered out)

The fastq files in `filtered-fastq` can be used as input for downstream processing, e.g. using the [ONT-snRNAseq-NextFlow pipeline](https://github.com/porchard/ONT-snRNAseq-NextFlow) for mapping and gene quantification.

## Adapters

MAS-Seq adapters were downloaded as follows:

```
wget https://downloads.pacbcloud.com/public/dataset/MAS-Seq/REF-MAS_adapters/MAS-Seq_Adapter_v1/MAS-Seq_Adapter_v1.barcodeset.xml
wget https://downloads.pacbcloud.com/public/dataset/MAS-Seq/REF-MAS_adapters/MAS-Seq_Adapter_v1/mas16_primers.fasta
wget https://downloads.pacbcloud.com/public/dataset/MAS-Seq/REF-MAS_adapters/MAS-Seq_Adapter_v1/mas16_primers.fasta.fai
```