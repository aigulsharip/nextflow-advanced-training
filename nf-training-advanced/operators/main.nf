#!/usr/bin/env nextflow


process MultiInput {
    //debug true
    input:
    val(smallNum)
    val(bigNum)

    script:
    "echo -n small is $smallNum and big is $bigNum"
}

process WriteBio {
    input: val(character)
    output: path('bio.csv')
    script:
    """
    echo "precinct,name,title" > bio.csv
    echo 99th,${character.name},${character.title} >> bio.csv
    """
}
workflow {
    Channel.of(1,2, 3, 4, 5) | map {it *it } | view
    Channel.of(1,2, 3, 4, 5).map{Integer num -> num * num}.view()

    def squareIt = {Integer num -> num * num}
    def addTwo = {it +2}
    //Channel.of (4,5).map(squareIt).view()
    //Channel.of (4,5).map(squareIt >> addTwo).view()

    def timesN = { multiplier, num -> num * multiplier }
    def timesTen = timesN.curry(10)

    // Channel.of( 1, 2, 3, 4, 5 )
    //     .map( timesTen )
    //     .view { value -> "Found '$value' (${value.getClass()})"}

    /*
    // splitCsv
    Channel.fromPath("data/samplesheet.csv")
        .splitCsv( header: true )
        .map { row ->
            [row.id, [file(row.fastq1), file(row.fastq2)]]
        }
        .view()
    */

    /*
    Channel.fromPath("data/samplesheet.csv")
        .splitCsv( header: true )
        .map { row ->
            def metaMap = [id: row.id, type: row.type, repeat: row.repeat]
            [metaMap, [file(row.fastq1), file(row.fastq2)]]
        }
        .view()    
    */

    /*
    //multimap
    Channel.fromPath("data/samplesheet.ugly.csv")
        .splitCsv( header: true )
        .multiMap { row ->
            tumor:
                def tumor_meta = [id: row.id, type:'tumor', repeat:row.repeat]
                [tumor_meta, file(row.tumor_fastq_1), file(row.tumor_fastq_2)]
            normal:
                def normal_meta = [id: row.id, type:'normal', repeat:row.repeat]
                [normal_meta, file(row.normal_fastq_1), file(row.normal_fastq_2)]
        }
        .set { samples }

    samples.tumor.view { sample -> "Tumor: $sample"}
    //samples.normal.view { sample -> "Normal: $sample"}  
    */

    // branch
    /*
    Channel.fromPath("data/samplesheet.csv")
        .splitCsv( header: true )
        .map { row -> [[id: row.id, repeat: row.repeat, type: row.type], [file(row.fastq1), file(row.fastq2)]] }
        .branch { meta, _reads ->
            tumor: meta.type == "tumor"
            normal: meta.type == "normal"
        }
        .set { samples }

    samples.tumor.view { sample -> "Tumor: $sample"}
    samples.normal.view { sample -> "Normal: $sample"}
    */

    /*
    Channel.fromPath("data/samplesheet.csv")
        .splitCsv( header: true )
        .map { row -> [[id: row.id, repeat: row.repeat, type: row.type], [file(row.fastq1), file(row.fastq2)]] }
        .branch { meta, reads ->
            tumor: meta.type == "tumor" 
            return [meta + [type: 'abnormal'], reads]
            normal: true
        }
        .set { samples }

    samples.tumor.view { sample -> "Abnormal: $sample"}
    samples.normal.view { sample -> "Normal: $sample"}
    */
    
    // MultiInput ensures order. But how?

    numbers = Channel.of( 1, 2, 3, 4, 5 )
        .multiMap { num ->
            small: num
            large: num * 10
        }
    numbers.small.view { num -> "Small: $num"}
    numbers.large.view { num -> "Large: $num"}

    //MultiInput(numbers.small, numbers.large)

    /*
    // groupTuple
    Channel.fromPath("data/samplesheet.csv")
        .splitCsv(header: true)
        .map { row ->
            def meta = [id: row.id, type: row.type]
            [meta, row.repeat, [row.fastq1, row.fastq2]]
        }
        .groupTuple()
        .transpose()
        .view()

     */


    //flatMap
    // Channel.of(1, 2)
    //     .flatMap { n -> [ n, n*10, n*100 ] }
    //     .view()   
    // Channel.of(1, 2)
    //     .flatMap { n -> [ n, [n*10, n*100 ]] }
    //     .view()   

    //flatmap real example
    // Channel.fromPath("data/datfiles/sample*/*.dat", checkIfExists: true)
    //     .map { myfile -> [myfile.getParent().name, myfile] }
    //     .groupTuple()
    //     .flatMap { id, files ->
    //         files
    //             .collate(3)
    //             .collect { chunk -> [ id, chunk ]
    //         }
    //     }
    //     .view()
    /*
    characters = Channel.of(
        ['name': 'Jake', 'title': 'Detective'],
        ['name': 'Rosa', 'title': 'Detective'],
        ['name': 'Terry', 'title': 'Sergeant'],
        ['name': 'Amy', 'title': 'Detective'],
        ['name': 'Charles', 'title': 'Detective'],
        ['name': 'Gina', 'title': 'Administrator'],
        ['name': 'Raymond', 'title': 'Captain'],
        ['name': 'Michael', 'title': 'Detective'],
        ['name': 'Norm', 'title': 'Detective']
    )

    characters
        .map { character -> character.name }
        //.collectFile()
        .collectFile(name: 'people.txt', newLine: true)

        .view()

    characters
    .collectFile(newLine: true, storeDir: 'results') { character ->
      def filename = "${character.title}s.txt"
      def article = character.title.toLowerCase() =~ ~/^[aeiou]/ ? 'an' : 'a'
      def text = "${character.name} is ${article} ${character.title}"
        [filename, text]
    }
    .view()

    WriteBio(characters)
    .collectFile(name: 'characters.csv', storeDir: 'results')
    .view()
    */
}


    
    
    




