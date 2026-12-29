`timescale 1ns/1ps
`define T #12
module OSC14(output reg p8); initial begin p8=0; #900; forever #34.92 p8=~p8; end endmodule
module T00(input p1,p2,p4,p5,p9,p10,p12,p13,output p3,p6,p8,p11); assign `T p3=~(p1&p2),p6=~(p4&p5),p8=~(p9&p10),p11=~(p12&p13); endmodule
module T02(input p2,p3,p5,p6,p8,p9,p11,p12,output p1,p4,p10,p13); assign `T p1=~(p2|p3),p4=~(p5|p6),p10=~(p8|p9),p13=~(p11|p12); endmodule
module T04(input p1,p3,p5,p9,p11,p13,output p2,p4,p6,p8,p10,p12); assign `T p2=~p1,p4=~p3,p6=~p5,p8=~p9,p10=~p11,p12=~p13; endmodule
module T08(input p1,p2,p4,p5,p9,p10,p12,p13,output p3,p6,p8,p11); assign `T p3=(p1&p2),p6=(p4&p5),p8=(p9&p10),p11=(p12&p13); endmodule
module T32(input p1,p2,p4,p5,p9,p10,p12,p13,output p3,p6,p8,p11); assign `T p3=(p1|p2),p6=(p4|p5),p8=(p9|p10),p11=(p12|p13); endmodule
module T86(input p1,p2,p4,p5,p9,p10,p12,p13,output p3,p6,p8,p11); assign `T p3=(p1^p2),p6=(p4^p5),p8=(p9^p10),p11=(p12^p13); endmodule
module T11(input p1,p2,p13,p3,p4,p5,p9,p10,p11,output p12,p6,p8); assign `T p12=p1&p2&p13,p6=p3&p4&p5,p8=p9&p10&p11; endmodule
module T20(input p1,p2,p4,p5,p9,p10,p12,p13,output p6,p8); assign `T p6=~(p1&p2&p4&p5),p8=~(p9&p10&p12&p13); endmodule
module T51(input p1,p12,p13,p9,p10,p11,p2,p3,p4,p5,output p8,p6); assign `T p8=~((p1&p12&p13)|(p9&p10&p11)),p6=~((p2&p3)|(p4&p5)); endmodule
module T74(input p1,p2,p3,p4,p13,p12,p11,p10,output p5,p6,p9,p8);
 reg a,b; initial begin a=$random;b=$random; end
 always @(posedge p3 or negedge p1 or negedge p4) if(!p1)a<=0;else if(!p4)a<=1;else a<=p2;
 always @(posedge p1) if(!p4)a<=1; always @(posedge p10) if(!p13)b<=0;
 always @(posedge p11 or negedge p13 or negedge p10) if(!p13)b<=0;else if(!p10)b<=1;else b<=p12;
 always @(posedge p13) if(!p10)b<=1; always @(posedge p4) if(!p1)a<=0;
 assign `T p5=a|~p4,p6=~a|~p1,p9=b|~p10,p8=~b|~p13; endmodule
module T138(input p1,p2,p3,p4,p5,p6,output p15,p14,p13,p12,p11,p10,p9,p7);
 wire [7:0] y=(p6&~p4&~p5)?~(8'd1<<{p3,p2,p1}):8'hff; assign #22 {p7,p9,p10,p11,p12,p13,p14,p15}=y; endmodule
module T151(input p1,p2,p3,p4,p7,p9,p10,p11,p12,p13,p14,p15,output p5,p6);
 wire [7:0] d={p12,p13,p14,p15,p1,p2,p3,p4}; assign #18 p5=~p7&d[{p9,p10,p11}],p6=~(~p7&d[{p9,p10,p11}]); endmodule
module T251(input p1,p2,p3,p4,p7,p9,p10,p11,p12,p13,p14,p15,output p5,p6);
 wire [7:0] d={p12,p13,p14,p15,p1,p2,p3,p4}; assign #20 p5=p7?1'bz:d[{p9,p10,p11}]; assign #20 p6=p7?1'bz:~d[{p9,p10,p11}]; endmodule
module T153(input p1,p2,p3,p4,p5,p6,p10,p11,p12,p13,p14,p15,output p7,p9);
 wire [3:0] a={p3,p4,p5,p6},b={p13,p12,p11,p10}; assign #20 p7=~p1&a[{p2,p14}],p9=~p15&b[{p2,p14}]; endmodule
module T161(input p1,p2,p3,p4,p5,p6,p7,p9,p10,output p11,p12,p13,p14,p15);
 reg [3:0] q; initial q=$random; always @(posedge p2 or negedge p1) if(!p1)q<=0;else if(!p9)q<={p6,p5,p4,p3};else if(p7&p10)q<=q+1;
 assign #18 {p11,p12,p13,p14}=q; assign #24 p15=(&q)&p10; endmodule
module T166(input p1,p2,p3,p4,p5,p6,p7,p9,p10,p11,p12,p14,p15,output p13);
 reg [7:0] q; initial q=$random; always @(posedge p7 or negedge p9) if(!p9)q<=0;else if(!p6)begin if(!p15)q<={p14,p12,p11,p10,p5,p4,p3,p2};else q<={q[6:0],p1};end
 assign #20 p13=q[7]; endmodule
module T174(input p1,p3,p4,p6,p9,p11,p13,p14,output p2,p5,p7,p10,p12,p15);
 reg [5:0] q; initial q=$random; always @(posedge p9 or negedge p1) if(!p1)q<=0;else q<={p14,p13,p11,p6,p4,p3}; assign #18 {p15,p12,p10,p7,p5,p2}=q; endmodule
module T175(input p1,p4,p5,p9,p12,p13,output p2,p3,p7,p6,p10,p11,p15,p14);
 reg [3:0] q; initial q=$random; always @(posedge p9 or negedge p1) if(!p1)q<=0;else q<={p13,p12,p5,p4}; assign #16 {p15,p10,p7,p2}=q,{p14,p11,p6,p3}=~q; endmodule
module T194(input p1,p2,p3,p4,p5,p6,p7,p9,p10,p11,output p12,p13,p14,p15);
 reg [0:3] q; initial q=$random; always @(posedge p11 or negedge p1) if(!p1)q<=0;else case({p10,p9}) 3:q<={p3,p4,p5,p6}; 1:q<={p2,q[0:2]}; 2:q<={q[1:3],p7}; default:; endcase
 assign #16 {p15,p14,p13,p12}=q; endmodule
module T195(input p1,p2,p3,p4,p5,p6,p7,p9,p10,output p11,p12,p13,p14,p15);
 reg [0:3] q; initial q=$random; wire s=(~q[0]&p2)|(q[0]&p3); always @(posedge p10 or negedge p1) if(!p1)q<=0;else if(!p9)q<={p4,p5,p6,p7};else q<={s,q[0:2]};
 assign #16 {p15,p14,p13,p12}=q,p11=~q[3]; endmodule
module T245(input p1,p19,inout p2,p3,p4,p5,p6,p7,p8,p9,p11,p12,p13,p14,p15,p16,p17,p18);
 assign `T {p18,p17,p16,p15,p14,p13,p12,p11}=(~p19&p1)?{p2,p3,p4,p5,p6,p7,p8,p9}:8'hzz;
 assign `T {p2,p3,p4,p5,p6,p7,p8,p9}=(~p19&~p1)?{p18,p17,p16,p15,p14,p13,p12,p11}:8'hzz; endmodule
module T257(input p1,p2,p3,p5,p6,p10,p11,p13,p14,p15,output p4,p7,p9,p12);
 assign #16 {p4,p7,p9,p12}=p15?4'bz:(p1?{p3,p6,p10,p13}:{p2,p5,p11,p14}); endmodule
module T259(input p1,p2,p3,p13,p14,p15,output p4,p5,p6,p7,p9,p10,p11,p12);
 reg [7:0] q; initial q=8'h00; always @* if(!p14) #2 q[{p3,p2,p1}]=p13; assign #20 {p12,p11,p10,p9,p7,p6,p5,p4}=q; endmodule
module T283(input p2,p3,p5,p6,p7,p11,p12,p14,p15,output p1,p4,p9,p10,p13);
 assign #20 {p9,p10,p13,p1,p4}={p12,p14,p3,p5}+{p11,p15,p2,p6}+p7; endmodule
module T367(input p1,p2,p4,p6,p10,p12,p14,p15,output p3,p5,p7,p9,p11,p13);
 assign `T {p3,p5,p7,p9}=p1?4'bz:{p2,p4,p6,p10}; assign `T {p11,p13}=p15?2'bz:{p12,p14}; endmodule
module DRAM(input p2,p3,p4,p5,p6,p7,p9,p10,p11,p12,p13,p15,output p14);
 reg m[0:65535]; reg [7:0] r,c; reg o,en; integer i; wire [7:0] a={p9,p13,p10,p11,p12,p6,p7,p5}; realtime ta,td,tr,trf; reg [127:0] seen; integer bad=0;
 initial begin en=0;o=0;for(i=0;i<65536;i=i+1)m[i]=$random; end
 always @(a) begin ta=$realtime; if(!p4 && $realtime-tr<20 && $time>3000000) begin bad=bad+1; if(bad<4)$display("%m tRAH viol %t",$time); end end
 always @(p2) td=$realtime;
 always @(negedge p4) begin r=a;tr=$realtime; if(^a===1'bx && $time>3000000)$display("%m X row %t",$time); end
 always @(negedge p15) if(!p4) begin c=a; if($realtime-ta<0.1 && $time>3000000)$display("%m tASC viol");
   if(!p3) begin if($realtime-td<0.1)$display("%m tDS viol %t",$time); m[{c,r}]=p2; en=0; end else begin #75 o=m[{c,r}]; en=1; end end
 always @(negedge p3) if(!p15&&!p4) m[{c,r}]=p2;
 always @(posedge p15) en=#3 0;
 assign p14=en?o:1'bz; endmodule
module EPROM(input p2,p3,p4,p5,p6,p7,p8,p9,p10,p20,p21,p22,p23,p24,p25,p26,output p11,p12,p13,p15,p16,p17,p18,p19);
 parameter F="";parameter N=16384; reg [7:0] m[0:N-1]; initial $readmemh(F,m);
 wire [13:0] a={p26,p2,p23,p21,p24,p25,p3,p4,p5,p6,p7,p8,p9,p10}&(N-1); wire [13:0] ad; assign #250 ad=a; wire ce; assign #70 ce=~p22&~p20;
 assign {p19,p18,p17,p16,p15,p13,p12,p11}=ce?m[ad]:8'hzz; endmodule
module CPU(input p2,p4,p6,p37,p40,output p3,output p39,output reg p34,output p9,p10,p11,p12,p13,p14,p15,p16,p17,p18,p19,p20,p22,p23,p24,p25,inout p33,p32,p31,p30,p29,p28,p27,p26);
 wire [15:0] AB; wire [7:0] DO; wire WE; reg [15:0] a; reg [7:0] d,dq; reg w,dv;
 assign #15 p3=~p37; assign #15 p39=p37;
 wire [7:0] DI={p26,p27,p28,p29,p30,p31,p32,p33};
 cpu c(.clk(~p37),.reset(~p40),.AB(AB),.DI(DI),.DO(DO),.WE(WE),.IRQ(~p4),.NMI(~p6),.RDY(p2));
 assign {p25,p24,p23,p22,p20,p19,p18,p17,p16,p15,p14,p13,p12,p11,p10,p9}=a;
 initial begin w=0;dv=0;p34=1;a=0;end
 reg [15:0] na; reg nw; reg [7:0] nd;
 always @(negedge p37) begin na=AB;nw=WE;nd=DO; #35 a=~na; p34=1; dv=0; #115 a=na; p34=~nw; w=nw; d=nd; end
 always @(posedge p37) if(w) begin dq=~d; dv=1; #130 dq=d; end
 assign {p26,p27,p28,p29,p30,p31,p32,p33}=dv?dq:8'hzz; endmodule
module T09(input p1,p2,p4,p5,p9,p10,p12,p13,output p3,p6,p8,p11); assign `T p3=(p1&p2)?1'bz:0,p6=(p4&p5)?1'bz:0,p8=(p9&p10)?1'bz:0,p11=(p12&p13)?1'bz:0; endmodule
module T139(input p1,p2,p3,p13,p14,p15,output p4,p5,p6,p7,p9,p10,p11,p12);
 assign #20 {p7,p6,p5,p4}=p1?4'hf:~(4'd1<<{p3,p2}),{p9,p10,p11,p12}=p15?4'hf:~(4'd1<<{p13,p14}); endmodule
module T8T28(input p1,p15,p4,p7,p9,p12,output p2,p5,p11,p14,inout p3,p6,p10,p13);
 assign `T {p3,p6,p10,p13}=p15?{p4,p7,p9,p12}:4'bz; assign `T {p2,p5,p11,p14}=p1?4'bz:{p3,p6,p10,p13}; endmodule

module T157(input p1,p2,p3,p5,p6,p10,p11,p13,p14,p15,output p4,p7,p9,p12);
 assign #18 {p4,p7,p9,p12}=p15?4'b0:(p1?{p3,p6,p10,p13}:{p2,p5,p11,p14}); endmodule
module T244(input p1,p19,p2,p4,p6,p8,p11,p13,p15,p17,output p18,p16,p14,p12,p9,p7,p5,p3);
 assign `T {p18,p16,p14,p12}=p1?4'bz:{p2,p4,p6,p8}; assign `T {p9,p7,p5,p3}=p19?4'bz:{p11,p13,p15,p17}; endmodule
module SRAM(input p1,p2,input p12,p11,p10,p9,p8,p7,p6,p5,p27,p26,p23,p25,p4,p28,p3,p31,p22,p24,p29,p30,inout p13,p14,p15,p17,p18,p19,p20,p21);
 reg [7:0] m[0:524287]; integer i; initial for(i=0;i<524288;i=i+1) m[i]=$random;
 wire [18:0] a={p1,p30,p2,p31,p3,p28,p4,p25,p23,p26,p27,p5,p6,p7,p8,p9,p10,p11,p12}; wire [18:0] ad; assign #55 ad=a;
 wire [7:0] d={p21,p20,p19,p18,p17,p15,p14,p13}; realtime ta=0,td=0,tf=0,tr=0; integer bad=0;
 wire oe; assign #20 oe=~p24&p29&~p22; assign {p21,p20,p19,p18,p17,p15,p14,p13}=oe?m[ad]:8'hzz;
 always @(a) begin ta=$realtime; if(p29===0 && $time>3000000) begin bad=bad+1; if(bad<5)$display("SRAM addr moved during write %t",$time); end end
 always @(d) td=$realtime;
 always @(negedge p29) begin tf=$realtime; if(tf-ta<0.1 && $time>3000000)$display("SRAM tAS viol %t",$time); end
 always @(posedge p29) if($time>1000) begin tr=$realtime; if(tr-tf<45||tr-td<25) $display("SRAM pulse/setup viol %t",$time); m[a]=d; end endmodule
