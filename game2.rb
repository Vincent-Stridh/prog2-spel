require "Gosu"

class Jailwalker < Gosu::Window
  def initialize
    @width = 640
    @height = 480
    super(@width, @height)
    
    #player
    @x = @width/2
    @y = @height/2

    #map
    @layout
  end
  
  def update
    if Gosu.button_down?(Gosu::KB_W) then move(w) end
    if Gosu.button_down?(Gosu::KB_A) then move(a) end
    if Gosu.button_down?(Gosu::KB_S) then move(s) end
    if Gosu.button_down?(Gosu::KB_D) then move(d) end
  end

  def move(i)
    #X-moveset
    if i == w  && @position_x+1 != @wall && [1,3].include(@facing)
      if @facing_pos==true
        @position_x +=1
      else
        @position_x -=1
      end
    end
    if i == a && @facing-1 != @wall
      @facing-=1
    end 
    if i == s && @position_x-1 != @wall && [1,3].include(@facing)
      if @facing_pos == true 
        @position_x-=1
      else
        @position_x+=1
      end
    end
    if i == d && @facing+1 != @wall
      @facing+=1
    end
    
    #Y-moveset
    if i == w && @position_y+1
      if @facing == true
        @position_y+=1
      end
    end
    if i == a &&
    
    end

  def draw
    
  end
end

Jailwalker.new.show