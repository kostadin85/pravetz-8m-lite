`timescale 1ns/1ps
module tb; reg POR=1,FLASH=0,KBS=0; reg [6:0] KB=0; wire VIDEO,SYNC,BLANK; integer f,k; real MS;
 reg pd0=0; always @(negedge b.n_C07X_n) begin pd0=1; #300000 pd0=0; end
 board b(.POR(POR),.FLASH(FLASH),.PT0(pd0),.PT1(1'b0),.KB(KB),.KBS(KBS),.VIDEO(VIDEO),.SYNC(SYNC),.BLANK(BLANK));
 wire [7:0] D={b.n_D7,b.n_D6,b.n_D5,b.n_D4,b.n_D3,b.n_D2,b.n_D1,b.n_D0};
 wire [15:0] A={b.n_A15,b.n_A14,b.n_A13,b.n_A12,b.n_A11,b.n_A10,b.n_A9,b.n_A8,b.n_A7,b.n_A6,b.n_A5,b.n_A4,b.n_A3,b.n_A2,b.n_A1,b.n_A0};
 integer cont=0,drv; realtime cs=0;
 // bus contention: count active data-bus drivers
 always @* drv=(b.n_RAMSEL_n===0)+(b.n_ROMCE_n===0&&b.n_RD_n===0)+(b.n_DBDIR===0)+(b.n_C06X_n===0&&0);
 always @(drv) begin if(drv>1) cs=$realtime; else if(cs>0) begin if($realtime-cs>40&&$time>3000000) begin cont=cont+1; if(cont<6)$display("CONTENTION %0t A=%h %f ns",$time,A,$realtime-cs); end cs=0; end end
 integer led=0; real t0;
 initial begin if(!$value$plusargs("MS=%f",MS)) MS=60; #2000000 POR=0; #(MS*1000000);
   $display("SCREEN"); dump; $display("contention events %0d",cont); 
   f=$fopen("sim/video.txt","w"); k=1; #41000000 $fclose(f); $finish; end
 always @(posedge b.n_CLK14M) if(k==1) $fwrite(f,"%b%b\n",VIDEO===1,SYNC===1);
 // waveform of one write cycle in 14M ticks
 integer wt=0;
 always @(posedge b.n_PHI0) if(b.n_RW===0 && wt==0 && $time>5000000) begin wt=1; t0=$realtime; end
 always @(b.n_RAS_n or b.n_AX or b.n_RAMWP_n or b.n_RAMWE_n or D) if(wt==1 && $realtime-t0<560) $display("  wr +%0.0fns RAS%b AX%b CAS%b WE%b D=%h",$realtime-t0,b.n_RAS_n,b.n_AX,b.n_RAMWP_n,b.n_RAMWE_n,D);
 initial begin k=0; #7000000 ; end
 reg [15:0] ad; reg [7:0] ch; integer r,c;
 task dump; for(r=0;r<24;r=r+1) begin for(c=0;c<40;c=c+1) begin ad=16'h400+(r%8)*128+(r/8)*40+c; ch=b.U50.m[ad]&8'h7f; if(ch<32)ch=ch+64; $write("%c",ch);end $write("|\n");end endtask
 // slot card model at slot 6: reads return A5 (Cn00) / DEVSEL returns 3C
 wire slotrd=b.n_RW===1 && (b.n_IOSEL6_n===0||b.n_DEVSEL6_n===0);
 assign {b.n_D7,b.n_D6,b.n_D5,b.n_D4,b.n_D3,b.n_D2,b.n_D1,b.n_D0}=slotrd?(b.n_IOSEL6_n===0?8'hA5:8'h3C):8'hzz;
 task key(input [6:0] c); begin KB=c; #30000 KBS=1; #20000 KBS=0; end endtask
`ifdef ORIG
 // Original 8M ROM (run_original.bat)
 defparam b.U58.F="sim/rom_orig.hex";
 // the monitor does JSR before TXS: without this the model has an unknown stack pointer
 initial begin b.U20.c.AXYS[0]=0; b.U20.c.AXYS[1]=0; b.U20.c.AXYS[2]=0; b.U20.c.AXYS[3]=8'hFF; end
 // empty slots must read as something defined, not X
 pullup(b.n_D0);
 pullup(b.n_D1);
 pullup(b.n_D2);
 pullup(b.n_D3);
 pullup(b.n_D4);
 pullup(b.n_D5);
 pullup(b.n_D6);
 pullup(b.n_D7);
 initial begin wait(MS>0); #(2000000+MS*0.6e6);
  #2000000 key(7'h50);
  #2000000 key(7'h52);
  #2000000 key(7'h49);
  #2000000 key(7'h4e);
  #2000000 key(7'h54);
  #2000000 key(7'h20);
  #2000000 key(7'h32);
  #2000000 key(7'h2b);
  #2000000 key(7'h33);
  #2000000 key(7'h0d);
 end
`else
 reg [7:0] K1; initial begin wait(MS>0); if(!$value$plusargs("K=%h",K1)) K1=8'h4b; #(2000000+MS*0.45e6) key(7'h38); #3000000 key(K1); end
`endif
endmodule
