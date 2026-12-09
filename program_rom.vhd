library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.risc8_pkg.all;

entity program_rom is
  port(address : in byte_t; data : out instruction_t);
end entity;

architecture rtl of program_rom is
  -- Memoria que guarda las instrucciones que ejecuta el procesador.
  -- El bit 2 de las entradas selecciona el modo automático o manual.
  constant ROM : rom_t := (
     0 => ins(OP_LD,0,0,16#F0#), -- Lee el estado de los interruptores.
     1 => ins(OP_LDI,3,0,4),
     2 => ins(OP_AND,0,3),
     3 => ins(OP_JZ,0,0,20), -- Si está en modo manual, salta a esa parte.

     -- Modo automático: cambia la secuencia de las salidas.
     4 => ins(OP_LD,1,0,0),
     5 => ins(OP_MOV,2,1),
     6 => ins(OP_SHR,2),
     7 => ins(OP_XOR,2,1),
     8 => ins(OP_ST,2,0,16#F2#), -- Envía el valor a las salidas.

     -- Revisa si ya es momento de avanzar al siguiente estado.
     9 => ins(OP_LD,0,0,16#F1#),
    10 => ins(OP_LDI,3,0,1),
    11 => ins(OP_AND,0,3),
    12 => ins(OP_JZ,0,0,0),
    13 => ins(OP_ST,0,0,16#F1#),
    14 => ins(OP_ADDI,1,0,1),
    15 => ins(OP_LDI,3,0,3),
    16 => ins(OP_AND,1,3),
    17 => ins(OP_ST,1,0,0),
    18 => ins(OP_JMP,0,0,0),

     -- Modo manual: las salidas dependen de los interruptores.
    20 => ins(OP_LD,0,0,16#F0#),
    21 => ins(OP_LDI,3,0,3),
    22 => ins(OP_AND,0,3),
    23 => ins(OP_ST,0,0,16#F2#), -- Actualiza las salidas.

     -- Reinicia el estado automático y el temporizador.
    24 => ins(OP_LDI,1,0,0),
    25 => ins(OP_ST,1,0,0),
    26 => ins(OP_ST,1,0,16#F1#),
    27 => ins(OP_JMP,0,0,0),

    others => ins(OP_NOP));
begin
  -- Entrega la instrucción que corresponde a la dirección recibida.
  data <= ROM(to_integer(unsigned(address)));
end architecture;
