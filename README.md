# Project Compile Steps
### Assembler
```
cd .\ECE352_Project\
cd .\multicycle_assembler\ 
./asm ..\ECE352_specific\TestPrograms\wk1test1.s
```
Move `data.mim` and `data.mim.mif` into `processor_v3_verilog`

### ModelSim
Open `processor_v3_verilog` directory in ModelSim
```
do compile.do
do simulate.do data.mim.mif
do wave.do
run 2500 ns
```
