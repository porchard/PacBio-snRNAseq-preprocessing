#!/usr/bin/env nextflow

nextflow.enable.dsl=2

BAM_GLOB = params.bam_glob
ADAPTERS = params.adapters


process segment {

    container "docker://porchard/skera:1.4.0"
    publishDir "${params.results}/segment", mode: 'symlink'
    memory { 7.GB * task.attempt }
    time '24h'
    maxRetries 3
    errorStrategy {task.attempt <= maxRetries ? 'retry' : 'ignore'}
    cache 'lenient'
    tag "${prefix}"
    cpus 10

    input:
    tuple val(prefix), path(bam), path(adapters)

    output:
    tuple val(prefix), path("${prefix}.skera.bam"), emit: bam
    tuple val(prefix), path("${prefix}.*")

    """
    skera split --log-level INFO --num-threads $task.cpus $bam $adapters ${prefix}.skera.bam
    """

}


process make_fastq {

    container "library://porchard/default/general:20220107"
    publishDir "${params.results}/fastq", mode: 'symlink'
    memory { 5.GB * task.attempt }
    time '24h'
    maxForks 100
    maxRetries 3
    errorStrategy {task.attempt <= maxRetries ? 'retry' : 'ignore'}
    cache 'lenient'
    tag "${prefix}"

    input:
    tuple val(prefix), path(bam)

    output:
    tuple val(prefix), path("${prefix}.fastq.gz")

    """
    samtools fastq -0 ${prefix}.fastq.gz -1 ${prefix}.1.fastq.gz -2 ${prefix}.2.fastq.gz -n $bam
    """

}


process remove_reads_with_length_0 {

    container "library://porchard/default/general:20220107"
    publishDir "${params.results}/filtered-fastq", mode: 'symlink'
    memory { 5.GB * task.attempt }
    time '24h'
    maxForks 100
    maxRetries 1
    errorStrategy {task.attempt <= maxRetries ? 'retry' : 'ignore'}
    cache 'lenient'
    tag "${prefix}"

    input:
    tuple val(prefix), path(fastq)

    output:
    tuple val(prefix), path("${prefix}.filtered.fastq.gz")

    """
    filter-records-with-length-0.py $fastq | gzip -c > ${prefix}.filtered.fastq.gz
    """

}


workflow {
    bams = Channel.fromPath(BAM_GLOB).map({it -> [it.getName().tokenize('.')[0], it]})
    adapters = Channel.fromPath(ADAPTERS)

    segment(bams.combine(adapters)).bam | make_fastq | remove_reads_with_length_0
}
