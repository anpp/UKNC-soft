{$A+,B-,D+,E-,F-,G-,I+,L+,N+,O-,P-,Q-,R-,S+,T-,V+,X+,Y+}
{$M 16384,0,655360}

uses crt;



const
     n=50;


type
    TMatrixOfNode=array[0..1,0..n] of real;
    TVector=array[0..n] of real;
    TVectorOfCoef=array[0..n]of real;
    T3DMatrix=array[1..n-1,1..n-1] of real;



procedure compute(var A:T3DMatrix; var B:TVector; n:byte; var X:TVector);
var
  i:byte;
  U,V:TVector;
begin
  U[1]:=B[1]/A[1,1];
  V[1]:=-A[1,2]/A[1,1];
  for i:=2 to n-1 do
    begin
      U[i]:=(B[i]-A[i,i-1]*U[i-1])/(A[i,i-1]*V[i-1]+A[i,i]);
      V[i]:=-A[i,i+1]/(A[i,i-1]*V[i-1]+A[i,i]);
    end;
  U[n]:=(B[n]-A[n,n-1]*U[n-1])/(A[n,n-1]*V[n-1]+A[n,n]);
  X[n]:=U[n];
  V[n]:=0;
  for i:=n-1 downto 1 do
    X[i]:=U[i]+V[i]*X[i+1];
end;








procedure graph; assembler;
asm
push ax
mov ah,0
mov al,12h
int 10h
MOV DX,3CEH
MOV AL,5
OUT DX,AL
INC DX
SUB AX,AX
OUT DX,AL
pop ax
end;

procedure text; assembler;
asm
push ax
mov ah,0
mov al,3
int 10h
pop ax
end;

procedure putpixel(x,y:word;cvet:byte); assembler;
asm
push ax
push es
push bx
push di
push cx
push dx
mov ax,x
cmp ax,639
jnb @exit
mov ax,y
cmp ax,479
jnb @exit
mov ax,0a000h
mov es,ax
mov ax,x
mov cl,8
div cl
push ax
mov ax,y
mov dx,80
mul dx
mov bx,ax
pop ax
push ax
xor ah,ah
add bx,ax
mov al,es:[bx]
mov dx,3c4h
mov al,2
out dx,al
mov al,0fh
inc dx
out dx,al
mov dx,3ceh
mov al,8
out dx,al
inc dx
pop ax
mov al,10000000b
mov cl,ah
shr al,cl
out dx,al
mov byte ptr es:[bx],0
mov al,2
mov dx,3c4h
out dx,al
mov al,cvet
inc dx
out dx,al
mov byte ptr es:[bx],11111111b
@exit:
pop dx
pop cx
pop di
pop bx
pop es
pop ax
end;

procedure line(x,y,x1,y1:word;cvet:byte);
var i,xx,yy:integer;
begin
xx:=0;
yy:=0;
if y1=2 then yy:=1 else xx:=1;
for i:=1 to x1 do begin
    putpixel(x,y,cvet);
    x:=x+xx;
    y:=y+yy;
    end;
end;





var
   MatrixOfNode:TMatrixOfNode;
   i,j,x,y,odin,xe,ye,xm,ym,km:integer;
   C,D,B:Tvector;
   h:array[1..n] of real;
   ThDMatrix:T3DMatrix;
   Vector:TVector;
   xp,yp,l:extended;
   da:boolean;
   MaxNode:byte;

begin
da:=false;
asm
mov ax,0
int 33h
mov x,ax;
end;
for i:=0 to n do
    MatrixOfNode[0,i]:=10000;
if x=0 then begin
   writeln('Драйвер мыши не загружен!!!');
   readkey;
   halt;
   end;


repeat
graph;

odin:=20;
x:=320;
y:=240;
i:=x;
j:=x;
repeat
      i:=i+odin;
      j:=j-odin;
      line(i,0,700,2,8);
      line(j,0,700,2,8);
until (i>=640);
i:=y;
j:=y;
repeat
      i:=i+odin;
      j:=j-odin;
      line(0,i,700,1,8);
      line(0,j,700,1,8);
until (i>=480);
line(x,0,700,2,4);
line(0,y,700,1,4);

asm
mov ax,1
int 33h
end;

j:=0;


repeat
      asm
      push cx
      push dx
      push bx
      mov ax,3
      int 33h
      mov xm,cx
      mov ym,dx
      push bx
      and bx,1
      cmp bx,1
      je @left
      pop bx
      and bx,2
      cmp bx,2
      je @right
      jmp @ex
      @right:
      mov km,2
      jmp @exit
      @left:
      mov km,1
      jmp @exit
      @ex:
      mov km,0
      @exit:
      pop bx
      pop dx
      pop cx
      end;
      if km=1 then
      begin
         delay(10);
         xm:=round(xm/odin);
         xm:=xm*odin;
         ym:=round(ym/odin);
         ym:=ym*odin;
         for i:=0 to j do
             if ((MatrixOfNode[0,i]=(xm-x)/odin)) then
                begin
                da:=true;
                {break;}
                end;
         if not da then begin
         MatrixOfNode[0,j]:=(xm-x)/odin;
         MatrixOfNode[1,j]:=(y-ym)/odin;
         inc(j);
         asm
         mov ax,2
         int 33h
         end;
         putpixel(xm+1,ym,14);
         putpixel(xm-1,ym,14);
         putpixel(xm,ym+1,14);
         putpixel(xm,ym-1,14);
         putpixel(xm,ym,14);
         asm
         mov ax,1
         int 33h
         end;
         end;
      end;
      da:=false;
      if (km=2)and(j>2) then break;
until j>=n;
MaxNode:=j-1;


 for j := MaxNode downto 2 do
       for i := 0 to j-1 do
          if MatrixOfNode[0,i] > MatrixOfNode[0,i+1] then
          begin
             l:=MatrixOfNode[0,i];
             MatrixOfNode[0,i]:= MatrixOfNode[0,i+1];
             MatrixOfNode[0,i+1]:=l;
             l:=MatrixOfNode[1,i];
             MatrixOfNode[1,i]:=MatrixOfNode[1,i+1];
             MatrixOfNode[1,i+1]:=l;
          end;




{*******************************************}
for i:=1 to MaxNode do
    begin
    h[i]:=MatrixOfNode[0,i]-MatrixOfNode[0,i-1];
    end;

for i:=1 to MaxNode-2 do
    begin
    ThDMatrix[i,i+1]:=h[i];
    end;

for i:=1 to MaxNode-1 do
    begin
    ThDMatrix[i,i]:=2*(h[i]+h[i+1]);
    end;

for i:=2 to MaxNode-1 do
    begin
    ThDMatrix[i,i-1]:=h[i];
    end;
{*******************************************}
for i:=1 to MaxNode-1 do
    begin
    Vector[i]:=6*((MatrixOfNode[1,i+1]-MatrixOfNode[1,i])/h[i+1]-
                  (MatrixOfNode[1,i]-MatrixOfNode[1,i-1])/h[i]);
    end;

Compute(ThDMatrix,Vector,MaxNode-1,C);

for i:=1 to MaxNode do
    begin
    D[i]:=(C[i]-C[i-1])/h[i];
    B[i]:=(h[i]/2)*C[i] - (sqr(h[i])/6)*D[i] +
     (MatrixOfNode[1,i]-MatrixOfNode[1,i-1])/h[i];
     end;










asm
mov ax,2
int 33h
end;


for i:=1 to MaxNode do
    begin
         xp:=MatrixOfNode[0,i-1];
         repeat
         yp:= MatrixOfNode[1,i]+B[i]*(xp-MatrixOfNode[0,i])
          +(C[i]/2)*sqr(xp-MatrixOfNode[0,i])+
          (D[i]/6)*sqr(xp-MatrixOfNode[0,i])*(xp-MatrixOfNode[0,i]);
      xe:= Round(x+xp*odin); {экранные}
      ye:= Round(y-yp*odin); {координаты}
      PutPixel(xe, ye, 15);
      xp:=xp+0.0001;
         until xp>=MatrixOfNode[0,i];
    end;
asm
mov ax,1
int 33h
end;


until readkey=#27;
text;
end.

S1=2.646 + 5.684*X^1 + 3.646*X^2 + 0.608*X^3
S2=1.000 + 0.746*X^1 - 1.292*X^2 - 1.038*X^3
S3=1.000 + 0.746*X^1 - 1.292*X^2 + 0.545*X^3
S4=1.689 - 1.321*X^1 + 0.775*X^2 - 0.144*X^3
S5=0.311 + 0.746*X^1 - 0.258*X^2 + 0.029*X^3
