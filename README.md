# UV-Fluorescence
Datasets and code used in the paper: "UV fluorescence: an overlooked component of caterpillar anti-predator defence?" Datasets were collected by the main author during 2024. In this paper, we investigated the prevalence of UV fluorescing patterns in Lepidopteran larvae samples, and determined how different UV fluorescent patterns affected bird predation.

Data overview

The dataset "comp_data" includes the species name for each Lepidopteran larva specimen, their associated UV fluorescent patterns and visible spectrum predator defences. The dataset "exp_data" contains results from the field experiment, and contains data on the type of caterpillar model UV fluorescence pattern, and whether it had been pecked at by a predator.

Datasets information

    "Comp_data" was collected from blow dried specimens held by the National Museum of Scotland, Granton, Edinburgh, Scotland, UK. It contains the following columns:

    Species: the latin species name of the blow dried caterpillar
    UV: Presence or absence (1 or 0) of UV fluorescence on the caterpillar specimen
    UV_Pattern: type of UV fluorescent pattern observed (D=discrete pattern, e.g., stripes; U=uniform, i.e., all over coverage)
    UV_discrete: type of discrete UV fluorescent pattern observed (NS=not striped; S=striped)
    hair: Presence or absence (1 or 0) of hairs on specimen
    aposematism: Presence or absence (1 or 0) of aposematic markings on specimen
    eyespots: Presence or absence (1 or 0) of eyespot markings on specimen
    crypsis: Presence or absence (1 or 0) of cryptic colouration on specimens

    "Exp_data" was collected from a field experiment conducted in Bawsinch Nature Reserve, Edinburgh, Scotland, UK. It contains the following columns:

    day: day of the experiment being run (number associated with a Julian date)
    morph: type of UV fluorescent pattern painted onto caterpillar model
    pecked: Presence or absence (1 or 0) of peck marks on caterpillar model
    tree: genus of tree caterpillar was attached to

Data contact

Rhoslyn Howroyd - r.c.howroyd@sms.ed.ac.uk or rhoslyn.howroyd@gmail.com (data compilation and code writing)

Code

    The script "comp_analysis" was used to create figure 6, and used data "comp_data".
    The script "ex_analysis" was used to create Figure 7, Table 1 and Table 2.
    The script "phylo_tree" was used to create Figure S1

Authors

    Rhoslyn Howroyd - University of Edinburgh; r.c.howroyd@sms.ed.ac.uk
    Jamie Weir - University of Southern Denmark; JamieCWeir@outlook.com
    Matt Bell - University of Edinburgh; Matt.Bell@ed.ac.uk
