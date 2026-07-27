#!/usr/bin/env nextflow

nextflow.enable.dsl=2

params.input = "test/sample.fastq.gz"
params.outdir = "results"

workflow {
    // Vérifier si l'entrée est un fichier ou une liste de fichiers
    if (params.input instanceof String && params.input.contains('*')) {
        // C'est un pattern glob, utiliser files()
        input_files = file(params.input).collect()
    } else {
        // C'est un fichier unique
        input_files = [file(params.input)]
    }
    
    // Vérifier que des fichiers existent
    if (!input_files) {
        error "Aucun fichier trouvé pour ${params.input}"
    }
    
    // Lancer FastQC sur tous les fichiers
    FASTQC(input_files)
    
    // Résumer les rapports
    SUMMARY(FASTQC.out.report.collect())
}

process FASTQC {
    publishDir "${params.outdir}/fastqc", mode: 'copy'
    
    input:
    path input_file
    
    output:
    path "*.html", emit: report
    path "*.zip", emit: zip
    
    script:
    """
    fastqc ${input_file} -o .
    """
}

process SUMMARY {
    publishDir "${params.outdir}", mode: 'copy'
    
    input:
    path fastqc_reports
    
    output:
    path "summary.txt", emit: summary
    
    script:
    """
    echo "=== RÉSUMÉ DU CONTRÔLE QUALITÉ FASTQ ===" > summary.txt
    echo "Date: \$(date)" >> summary.txt
    echo "Nombre de rapports: \$(ls -1 ${fastqc_reports}/*.html 2>/dev/null | wc -l)" >> summary.txt
    echo "" >> summary.txt
    echo "Pipeline terminé avec succès !" >> summary.txt
    """
}
