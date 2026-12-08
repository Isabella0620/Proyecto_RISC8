library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.risc8_pkg.all;

-- Entidad encargada de realizar las operaciones de la ALU
entity alu8 is
  port(
    a,b : in byte_t;                  -- Datos de entrada
    op : in std_logic_vector(3 downto 0); -- Codigo de la operacion
    result : out byte_t;              -- Resultado de la operacion
    zero : out std_logic              -- Indica si el resultado es cero
  );
end entity;

architecture rtl of alu8 is
begin
  -- Proceso donde se realizan las operaciones
  process(a,b,op)
    variable v : unsigned(7 downto 0); -- Guarda temporalmente el resultado
  begin
    -- Se selecciona la operacion segun el codigo recibido
    case to_integer(unsigned(op)) is
      when OP_ADD | OP_ADDI => v := unsigned(a)+unsigned(b); -- Realiza la suma
      when OP_SUB | OP_CMP => v := unsigned(a)-unsigned(b); -- Realiza la resta
      when OP_AND => v := unsigned(a) and unsigned(b); -- Realiza la operacion AND
      when OP_OR => v := unsigned(a) or unsigned(b); -- Realiza la operacion OR
      when OP_XOR => v := unsigned(a) xor unsigned(b); -- Realiza la operacion XOR
      when OP_SHR => v := shift_right(unsigned(a),1); -- Desplaza los bits de a hacia la derecha
      when others => v := unsigned(a); -- Conserva el valor de a si no hay otra operacion
    end case;
    result <= std_logic_vector(v); -- Envia el resultado a la salida
    if v=0 then zero <= '1'; else zero <= '0'; end if; -- Indica si el resultado es cero
  end process;
end architecture;
