library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.risc8_pkg.all;

-- Nombre del componente principal de la CPU.
entity cpu8 is
  port(
       
       clk,reset : in std_logic;-- Entrada del reloj y señal para reiniciar el sistema.
       program_address : out byte_t;-- Salida que indica la dirección de la instrucción que se va a leer.
       program_data : in instruction_t;-- Entrada que recibe la instrucción desde la memoria de programa.
       data_address : out byte_t;-- Salida que indica la dirección donde se quiere acceder en la memoria de datos.
		 data_write : out byte_t;-- Salida que contiene el dato que se quiere guardar en la memoria.
       data_read : in byte_t;-- Entrada que recibe el dato leído desde la memoria.
       data_we : out std_logic;--Salida que permite activar la escritura en la memoria de datos.debug_pc : out byte_t;-- Salidas utilizadas para observar la dirección actual del programa.
       debug_ir : out instruction_t;-- Salida que permite observar la instrucción que se está ejecutando.
       debug_regs : out std_logic_vector(31 downto 0);-- Salida que muestra el contenido de los cuatro registros.
       debug_state : out std_logic_vector(1 downto 0);-- Salida que indica en qué estado se encuentra la CPU.

       -- Salida que muestra el resultado de la bandera de cero.
       debug_zero : out std_logic
       );
end entity;

architecture rtl of cpu8 is

  -- Estados que controlan el proceso de ejecución de las instrucciones.
  type state_t is (FETCH,DECODE,EXECUTE,HALTED);
  signal state : state_t := FETCH;

  -- Registros internos del procesador.
  signal pc : unsigned(7 downto 0) := (others=>'0');
  signal ir : instruction_t := (others=>'0');
  signal regs : reg_bank_t := (others=>(others=>'0'));
  signal z : std_logic := '0';

  -- Señales que identifican los registros y la operación que se va a realizar.
  signal rd,rs : natural range 0 to 3 := 0;
  signal opcode : natural range 0 to 15 := 0;

  -- Señales utilizadas para conectar y obtener el resultado de la ALU.
  signal alu_a,alu_b,alu_result : byte_t;
  signal alu_z : std_logic;

begin

  -- Se identifican los datos de la instrucción y los registros que se van a utilizar.
  opcode <= to_integer(unsigned(ir(15 downto 12)));
  rd <= to_integer(unsigned(ir(11 downto 10)));
  rs <= to_integer(unsigned(ir(9 downto 8)));

  alu_a <= regs(rd);
  alu_b <= ir(7 downto 0) when opcode=OP_ADDI else regs(rs);

  -- Conexión con la ALU, encargada de realizar las operaciones matemáticas y lógicas.
  alu: entity work.alu8 port map(alu_a,alu_b,ir(15 downto 12),alu_result,alu_z);

  -- Conexiones con la memoria de programa y la memoria de datos.
  program_address <= std_logic_vector(pc);
  data_address <= ir(7 downto 0);
  data_write <= regs(rd);
  data_we <= '1' when state=EXECUTE and opcode=OP_ST and reset='0' else '0';

  -- Señales de salida para revisar el estado y los datos internos durante la simulación.
  debug_pc <= std_logic_vector(pc);
  debug_ir <= ir;
  debug_regs <= regs(3)&regs(2)&regs(1)&regs(0);
  debug_zero <= z;

  -- Cada estado tiene un código para poder identificarlo durante la simulación.
  with state select debug_state <= "00" when FETCH, "01" when DECODE,
                                  "10" when EXECUTE, "11" when HALTED;

  -- Proceso principal que controla el funcionamiento de la CPU con el reloj.
  process(clk)
  begin
    if rising_edge(clk) then

      -- Al activar reset, se limpian los registros y el procesador vuelve al estado inicial.
      if reset='1' then
        pc <= (others=>'0'); ir <= (others=>'0');
        regs <= (others=>(others=>'0')); z <= '0'; state <= FETCH;
      else

        -- Se realizan las acciones correspondientes según el estado actual.
        case state is
          when FETCH =>
            ir <= program_data;
            pc <= pc+1;
            state <= DECODE;

          when DECODE => state <= EXECUTE;

          when EXECUTE =>
            state <= FETCH;

            -- Se selecciona la instrucción que debe realizar el procesador.
            case opcode is
              when OP_LDI => regs(rd) <= ir(7 downto 0);
              when OP_MOV => regs(rd) <= regs(rs);

              -- Operaciones que utilizan la ALU y actualizan la bandera de cero.
              when OP_ADD | OP_SUB | OP_AND | OP_OR | OP_XOR | OP_SHR | OP_ADDI =>
                regs(rd) <= alu_result; z <= alu_z;

              when OP_CMP => z <= alu_z;
              when OP_LD => regs(rd) <= data_read;

              -- Instrucciones que permiten cambiar la dirección de ejecución.
              when OP_JMP => pc <= unsigned(ir(7 downto 0));
              when OP_JZ => if z='1' then pc <= unsigned(ir(7 downto 0)); end if;

              -- Detiene el procesador cuando recibe la instrucción HALT.
              when OP_HALT => state <= HALTED;

              -- La instrucción ST se realiza mediante el bus de datos en este flanco de reloj.
              when others => null;
            end case;

          -- El procesador permanece detenido en este estado.
          when HALTED => null;
        end case;
      end if;
    end if;
  end process;
end architecture;
