

This repository is updated from the MTAD repository available in https://github.com/OpsPAI/MTAD 

We took the code from  Jinyang Liu, Wenwei Gu, Zhuangbin Chen, Yichen Li, Yuxin Su, Michael R. Lyu. [MTAD: Tools and Benchmarks for Multivariate Time Series Anomaly Detection](https://arxiv.org/pdf/2401.06175.pdf) as the base code and added our own datasets to evaluate the benchmarks. 

In a separate folder, AAAI U2 detection code, we have all the code required to replicate the results from the submitted paper.


We have six new datasets (4 uploaded due to size constraints of 100 MB in github) in the benchmark/data/ folder.

The uploaded datasets are for the examples: F8Slow, F8Stuck, UAVEMA, and UAVSimG.

The data for AIDPhantom and AIDCartridge are too big to be uploaded in github as a single file and hence the implementations are broken. If the paper is accepted then the link to our academic institution will be published where the AIDPhantom and AIDCartridge data can be downloaded. 

To run benchmark examples on our dataset kindly select a benchmark method, say LODA_benchmark.py in the benchmark example and change line number 23 to "loda_F8Stuck" for example. Then follow the instructions in https://github.com/OpsPAI/MTAD  README.md file to run the benchmark.

#### Running the code for the SPIE-AD.

To run the code for SPIE-ADS that uses SindyMPC as the model recovery process, one needs to use Matlab 2022b or later versions. 

First the git repository https://github.com/eurika-kaiser/SINDY-MPC needs to be compied in the local matlab workspace folder. Then one can go to the U2Detect folder and run the corresponding matlab files. Make sure to add all folders with subfolders in your matlab path.

To run the F8 examples please run the F8AnomalySINDYTrain.m and for the UAV example please run the UAVAnomalySINDYTrain.m
