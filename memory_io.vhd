library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.risc8_pkg.all;

entity memory_io is
  generic(
         -- Frecuencia del reloj y tiempo de espera del temporizador.
         CLK_HZ : positive := 50000000; 
			STEP_SECONDS : positive := 5
			);
  port(
       
       clk,reset : in std_logic; -- Entradas principales del sistema.
       address,write_data : in byte_t; -- Dirección de memoria y dato que se desea guardar.
       write_enable : in std_logic;-- Señal que permite escribir datos.
       read_data : out byte_t;-- Dato que se obtiene al realizar una lectura.
       switches : in std_logic_vector(2 downto 0);-- Entradas que reciben el estado de los interruptores
       actuators : out std_logic_vector(1 downto 0));-- Salidas que controlan los actuadores.
end entity;

architecture rtl of memory_io is

  -- Memoria RAM que permite guardar hasta 128 datos de 8 bits.
  type ram_t is array (0 to 127) of byte_t;
  signal ram : ram_t := (others=>(others=>'0'));

  -- Registro que almacena el estado de los actuadores.
  signal outputs : std_logic_vector(1 downto 0) := "00";

  -- Se calcula la cantidad de ciclos que debe esperar el temporizador.
  constant PERIOD : positive := CLK_HZ*STEP_SECONDS;

  -- Contador utilizado para medir el tiempo.
  signal counter : natural range 0 to PERIOD-1 := 0;

  -- Señal que indica cuando el temporizador ha terminado.
  signal timer_pending : std_logic := '0';

begin

  -- Se conectan los valores guardados en outputs con las salidas de los actuadores.
  actuators <= outputs;

  -- Proceso encargado de leer los datos de la memoria y las entradas del sistema.
  process(address,ram,switches,outputs,timer_pending)
    variable n : natural;
  begin
    n := to_integer(unsigned(address));
    read_data <= (others=>'0');

    -- Se revisa la dirección para saber qué dato debe entregarse.
    if n<128 then read_data <= ram(n);
    elsif address=ADDR_INPUT then read_data <= "00000" & switches;
    elsif address=ADDR_TIMER then read_data <= "0000000" & timer_pending;
    elsif address=ADDR_OUTPUT then read_data <= "000000" & outputs;
    end if;
  end process;

  -- Proceso que controla la escritura en memoria y el funcionamiento del temporizador.
  process(clk)
  begin
    if rising_edge(clk) then

      -- Cuando se activa reset, se limpian la memoria, las salidas y el temporizador.
      if reset='1' then
        ram <= (others=>(others=>'0'));
        outputs <= "00"; counter <= 0; timer_pending <= '0';
      else

        -- La señal del temporizador queda activa hasta que el programa la reconozca.
        -- Así se evita perder el aviso cuando termina el tiempo.
        if counter=PERIOD-1 then
          counter <= 0; timer_pending <= '1';
        else counter <= counter+1;
        end if;

        -- Se revisa si está activada la señal para guardar un dato.
        if write_enable='1' then
          if unsigned(address)<128 then
            ram(to_integer(unsigned(address))) <= write_data;

          -- Se actualizan las salidas de los actuadores.
          elsif address=ADDR_OUTPUT then outputs <= write_data(1 downto 0);

          -- Se reinicia el temporizador y se limpia su aviso.
          elsif address=ADDR_TIMER then
            timer_pending <= '0'; counter <= 0;
          end if;
        end if;
      end if;
    end if;
  end process;
end architecture;
