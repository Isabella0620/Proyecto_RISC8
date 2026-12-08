library ieee;
use ieee.std_logic_1164.all;
use work.risc8_pkg.all;

-- Componente principal que conecta todos los módulos del sistema.
entity risc8_top is
  generic(CLK_HZ : positive := 50000000;
          STEP_SECONDS : positive := 5
			 );
			 
port(
    
    clk : in std_logic; -- Entrada del reloj
    reset_n : in std_logic;--señal de reinicio del sistema.

    -- Entradas que reciben el estado de los interruptores.
    sw_light,sw_fan,sw_auto : in std_logic;

    -- Salidas que controlan la luz y el ventilador.
    light_out,fan_out : out std_logic;

    -- Salidas adicionales para conectar los dispositivos externos.
    light_ext,fan_ext : out std_logic
);
		 
end entity;

architecture rtl of risc8_top is

  -- Señales utilizadas para controlar y sincronizar el reinicio.
  signal reset_pipe : std_logic_vector(1 downto 0) := "11";
  signal reset : std_logic;

  -- Señales que permiten sincronizar las entradas de los interruptores con el reloj.
  signal sw_meta,sw_sync : std_logic_vector(2 downto 0) := "000";

  -- Señales para comunicar el procesador con la memoria.
  signal pa,da,dw,dr : byte_t;
  signal instruction : instruction_t;
  signal we : std_logic;

  -- Señal que guarda el estado de las salidas del sistema.
  signal outputs : std_logic_vector(1 downto 0);

begin

  -- Control del reinicio: se activa inmediatamente y se libera
  -- siguiendo los ciclos del reloj.
  process(clk,reset_n)
  begin
    if reset_n='0' then reset_pipe <= "11";
    elsif rising_edge(clk) then reset_pipe <= reset_pipe(0)&'0';
    end if;
  end process;

  reset <= reset_pipe(1);

  -- Sincronización de los interruptores para que sus cambios
  -- puedan ser leídos correctamente por el sistema.
  process(clk)
  begin
    if rising_edge(clk) then
      if reset='1' then sw_meta <= "000"; sw_sync <= "000";
      else
        sw_meta <= sw_auto & sw_fan & sw_light;
        sw_sync <= sw_meta;
      end if;
    end if;
  end process;

  -- Conexión con la memoria ROM, donde se encuentran las instrucciones del programa.
  rom: entity work.program_rom port map(pa,instruction);

  -- Conexión con el procesador, encargado de leer y ejecutar las instrucciones.
  cpu: entity work.cpu8 port map(
    clk=>clk,reset=>reset,program_address=>pa,program_data=>instruction,
    data_address=>da,data_write=>dw,data_read=>dr,data_we=>we,
    debug_pc=>open,debug_ir=>open,debug_regs=>open,
    debug_state=>open,debug_zero=>open);

  -- Conexión con la memoria de datos y las entradas y salidas del sistema.
  -- También se configuran la frecuencia del reloj y el tiempo del temporizador.
  mem: entity work.memory_io
    generic map(CLK_HZ=>CLK_HZ,STEP_SECONDS=>STEP_SECONDS)
    port map(clk,reset,da,dw,we,dr,sw_sync,outputs);
	 
     -- Se conectan los valores de la memoria con las salidas de luz y ventilador.
     light_out <= outputs(0);
     fan_out <= outputs(1);

     -- Se envían los mismos estados a las salidas externas.
     light_ext <= outputs(0);
     fan_ext <= outputs(1);

end architecture;
