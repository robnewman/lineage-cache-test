nextflow.enable.dsl = 2

// Tiny deterministic pipeline for testing global cache + data lineage.
// No timestamps or random values, so the same inputs always give the same task hashes.

params.samples = 'a,b,c'     // comma-separated; change one value to force a partial rerun
params.outdir  = 's3://a-test-bucket-eend-us-east-1/lineage-globalcache-test'   // use a bucket path you can write to, e.g. s3://my-bucket/lineage-test

process MAKE {

    input:
    val x

    output:
    tuple val(x), path("${x}.txt")

    script:
    """
    echo "sample ${x}" > ${x}.txt
    """
}

process UPPER {
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(x), path(f)

    output:
    path "${x}.upper.txt"

    script:
    """
    tr a-z A-Z < ${f} > ${x}.upper.txt
    """
}

workflow {
    Channel.fromList(params.samples.tokenize(',')) | MAKE | UPPER
}
