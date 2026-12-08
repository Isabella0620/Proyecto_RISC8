library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Paquete que contiene los tipos de datos, instrucciones y direcciones
-- que se utilizan en los diferentes componentes del procesador.
package risc8_pkg is

  -- Tipos de datos utilizados para trabajar con 8 y 16 bits.
  subtype byte_t is std_logic_vector(7 downto 0);
  subtype instruction_t is std_logic_vector(15 downto 0);

  -- Banco de cuatro registros de 8 bits y memoria de instrucciones.
  type reg_bank_t is array (0 to 3) of byte_t;
  type rom_t is array (0 to 255) of instruction_t;

  -- Códigos que identifican las instrucciones que puede ejecutar el procesador.
  constant OP_NOP : natural := 0;
  constant OP_LDI : natural := 1;
  constant OP_MOV : natural := 2;
  constant OP_ADD : natural := 3;
  constant OP_SUB : natural := 4;
  constant OP_AND : natural := 5;
  constant OP_OR  : natural := 6;
  constant OP_XOR : natural := 7;
  constant OP_SHR : natural := 8;
  constant OP_LD  : natural := 9;
  constant OP_ST  : natural := 10;
  constant OP_JMP : natural := 11;
  constant OP_JZ  : natural := 12;
  constant OP_CMP : natural := 13;
  constant OP_ADDI: natural := 14;
  constant OP_HALT: natural := 15;

  -- Direcciones utilizadas para comunicarse con las entradas,
  -- el temporizador y las salidas del sistema
  constant ADDR_INPUT : byte_t := x"F0";
  constant ADDR_TIMER : byte_t := x"F1";
  constant ADDR_OUTPUT: byte_t := x"F2";

  -- Función encargada de formar las instrucciones con sus respectivos datos
  function ins(op : natural; rd : natural := 0; rs : natural := 0;
               imm : natural := 0) return instruction_t;
end package;

package body risc8_pkg is

  -- Se unen el código de operación, los registros y el valor adicional
  -- para formar una instrucción completa de 16 bits.
  function ins(op : natural; rd : natural := 0; rs : natural := 0;
               imm : natural := 0) return instruction_t is
  begin
    return std_logic_vector(to_unsigned(op,4)) &
           std_logic_vector(to_unsigned(rd,2)) &
           std_logic_vector(to_unsigned(rs,2)) &
           std_logic_vector(to_unsigned(imm,8));
  end function;
end package body;
