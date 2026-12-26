`timescale 1ns/1ps
module bench;

    reg [3:0] a,b;
    reg ci,sub;
    wire [1:0] ha,fa,hs,fs;
    wire [4:0] ripple,lookahead;
    wire [3:0] result;
    wire carry_borrow,overflow,zero;
    arithmetic dut(.*);

    integer i,x,y,c,total,signed_total,add,half_sum,half_diff,full_sum,full_diff;
    initial begin
        `ifndef VERILATOR
        $dumpfile("build/trace.vcd");
        $dumpvars(0,bench);
`endif
        for(i=0;i<1024;i=i+1) begin
            {a,b,sub,ci}=i[9:0];
            #1;
            x=int'(a); y=int'(b); c=int'(ci);
            add=x+y+c;
            total=sub ? x-y-c : add;
            half_sum=(x%2)+(y%2);
            half_diff=(x%2)-(y%2);
            full_sum=half_sum+c;
            full_diff=half_diff-c;
            if (x>=8) x=x-16;
            if (y>=8) y=y-16;
            signed_total=sub ? x-y-c : x+y+c;
            assert (ha===half_sum[1:0] && fa===full_sum[1:0]
                    && hs===half_diff[1:0] && fs===full_diff[1:0]
                    && ripple===add[4:0] && lookahead===add[4:0]
                    && result===total[3:0] && carry_borrow===(total<0 || total>15)
                    && overflow===(signed_total < -8 || signed_total > 7)
                    && zero===(total[3:0]==0))
                else $fatal(1,"a=%h b=%h sub=%b ci=%b result=%h expected=%d",a,b,sub,ci,result,total);
        end
        $display("PASS 1024 vectors | 512 add | 512 subtract | carry, borrow, overflow, zero");
        $finish;
    end

endmodule
