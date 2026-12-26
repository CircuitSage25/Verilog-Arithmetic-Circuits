`timescale 1ns/1ps

module half_adder(input a,b, output sum,carry);
    assign sum = a ^ b;
    assign carry = a & b;
endmodule

module full_adder(input a,b,ci, output sum,co);
    wire partial, first, second;
    half_adder h1(a,b,partial,first);
    half_adder h2(partial,ci,sum,second);
    assign co = first | second;
endmodule

module half_subtractor(input a,b, output diff,borrow);
    assign diff = a ^ b;
    assign borrow = ~a & b;
endmodule

module full_subtractor(input a,b,bi, output diff,bo);
    wire partial, first, second;
    half_subtractor h1(a,b,partial,first);
    half_subtractor h2(partial,bi,diff,second);
    assign bo = first | second;
endmodule

module ripple4(input [3:0] a,b, input ci, output [3:0] sum, output co);
    wire [4:0] c;
    assign c[0] = ci;
    genvar k;
    generate for(k=0;k<4;k=k+1) begin: stage
        full_adder fa(a[k],b[k],c[k],sum[k],c[k+1]);
    end endgenerate
    assign co = c[4];
endmodule

module cla4(input [3:0] a,b, input ci, output [3:0] sum, output co);
    wire [3:0] p = a ^ b;
    wire [3:0] g = a & b;
    wire c1 = g[0] | (p[0]&ci);
    wire c2 = g[1] | (p[1]&g[0]) | (&p[1:0] & ci);
    wire c3 = g[2] | (p[2]&g[1]) | (&p[2:1] & g[0]) | (&p[2:0] & ci);
    assign co = g[3] | (p[3]&g[2]) | (&p[3:2] & g[1])
                | (&p[3:1] & g[0]) | (&p & ci);
    assign sum = p ^ {c3,c2,c1,ci};
endmodule

module arithmetic(input [3:0] a,b, input ci,sub,
                  output [1:0] ha,fa,hs,fs, output [4:0] ripple,lookahead,
                  output [3:0] result, output carry_borrow,overflow,zero);
    half_adder h(a[0],b[0],ha[0],ha[1]);
    full_adder f(a[0],b[0],ci,fa[0],fa[1]);
    half_subtractor sh(a[0],b[0],hs[0],hs[1]);
    full_subtractor sf(a[0],b[0],ci,fs[0],fs[1]);
    ripple4 r(a,b,ci,ripple[3:0],ripple[4]);
    cla4 l(a,b,ci,lookahead[3:0],lookahead[4]);
    // For subtraction ci is borrow-in, so add ~b and 1-ci.
    wire raw_carry;
    wire [3:0] operand = b ^ {4{sub}};
    cla4 unit(a,operand,ci ^ sub,result,raw_carry);
    assign carry_borrow = raw_carry ^ sub;
    assign overflow = (a[3]==operand[3]) && (result[3]!=a[3]);
    assign zero = ~|result;
endmodule
