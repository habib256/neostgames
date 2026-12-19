// Banc optionnel sur RAM plate. Le chronomètre encadre l'appel, RTS compris.
#include "Moira.h"
#include <fstream>
#include <vector>
#include <iostream>
#include <algorithm>
using namespace moira;
using Bytes = std::vector<u8>;
constexpr u32 code=0x10000, src=0x20000, dst=0x400000, top=0xf00000, stop=0x8000;
struct Cpu : Moira {
    mutable Bytes mem = Bytes(1<<24);
    mutable u32 low=top;
    u32 begin=dst, end=0;
    u8 read8(u32 p) const override { return mem.at(p); }
    u16 read16(u32 p) const override { return read8(p)*256+read8(p+1); }
    u32 read32(u32 p) const override { return (u32(read16(p))<<16)|read16(p+2); }
    void write32(u32 p,u32 v) const override {write16(p,v>>16);write16(p+2,v);}
    u16 read16OnReset(u32 p) const override { return read16(p); }
    void write8(u32 p,u8 v) const override {
        if(p>=top-65536 && p<top) low=std::min(low,p);
        else if(p<begin || p>=end) throw std::runtime_error("write at "+std::to_string(p)+" beyond "+std::to_string(end));
        mem.at(p)=v;
    }
    void write16(u32 p,u16 v) const override {write8(p,v>>8);write8(p+1,v);}
    void init(u32 p,u32 v) {for(int i=4;i--;) {mem[p+i]=v;v>>=8;}}
};
Bytes load(const char *path){
    std::ifstream f(path,std::ios::binary);
    return Bytes(std::istreambuf_iterator<char>(f),{});
}
// Entrée simulée de Pexec. Le point d'arrêt précède la première
// instruction du programme original. Aucune fonction TOS n'est appelée.
int program(const Bytes &packed,const Bytes &expected) {
    constexpr u32 base=code-256;
    Cpu c;
    c.setModel(CPUModel::M68000);
    if(packed.empty() || expected.empty() || packed.size()>src*64 || expected.size()>src*64)
        return 2;
    c.begin=base;
    c.end=code+packed.size();
    std::copy(packed.begin(),packed.end(),c.mem.begin()+code);
    c.init(base,base); c.init(base+4,top); c.init(base+8,code);
    c.init(0,top-8); c.init(4,code); c.init(top-4,base);
    c.reset();
    auto start=c.getClock();
    do {
        if(c.getClock()-start>20000000LL+50000LL*expected.size() ||
           (c.getPC()<code || (c.getPC()>=c.end && c.getPC()<top-65536) || c.getPC()>=top))
            throw std::runtime_error("bootstrap PC or timeout");
        c.execute();
    } while(c.getPC()!=code);
    if(!std::equal(expected.begin(),expected.end(),c.mem.begin()+code))
        throw std::runtime_error("relocated program or BSS mismatch");
    std::cout<<c.getClock()-start<<" "<<top-c.low<<"\n";
    return 0;
}
int main(int argc,char **argv) try {
    if(argc!=4) return 2;
    if(std::string(argv[1])=="--prg") return program(load(argv[2]),load(argv[3]));
    auto bin=load(argv[1]), in=load(argv[2]), out=load(argv[3]);
    if(bin.empty()||in.empty()||out.empty()||bin.size()>src-code ||
       in.size()+16>dst-src || out.size()>top-65536-dst) return 2;
    Cpu c;
    c.setModel(CPUModel::M68000);
    c.end=dst+out.size();
    std::copy(bin.begin(),bin.end(),c.mem.begin()+code);
    std::copy(in.begin(),in.end(),c.mem.begin()+src);
    for(size_t i=0;i<out.size();++i) c.mem[dst+i]=~out[i];
    c.init(0,top-4); c.init(4,code); c.init(top-4,stop);
    c.reset();
    c.setA(0,src); c.setA(1,dst); c.setD(0,in.size()); c.setD(1,out.size());
    auto start=c.getClock();
    while(c.getPC()!=stop){
        if(c.getPC()<code || c.getPC()>=code+bin.size() ||
           c.getClock()-start>20000000LL+50000LL*out.size()) throw std::runtime_error("bad PC or timeout");
        c.execute();
    }
    if((std::string(argv[1]).ends_with("/lzma.bin") && c.getD(0)) || c.getA(7)!=top || !std::equal(out.begin(),out.end(),c.mem.begin()+dst))
        throw std::runtime_error("output or stack mismatch");
    std::cout<<c.getClock()-start<<" "<<top-c.low<<"\n";
} catch(const std::exception &e){std::cerr<<e.what()<<"\n";return 1;}
