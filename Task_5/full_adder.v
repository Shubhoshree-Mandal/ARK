module full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);
    wire axb;
    wire and1;
    wire and2;

    xor (axb,  a, b);
    xor (sum,  axb, cin);
    and (and1, a, b);
    and (and2, axb, cin);
    or  (cout, and1, and2);
endmodule