require "gosu"
require_relative "Lander" #Används inte just nu

class Lander
  attr_accessor :lm, :lw, :lh, :lander, :lx, :ly, :center_y, :angle
  def initialize
    @landerPic = Gosu::Image.new("media/img/lander.png")
    @lx = 0
    @ly = 0
    @lh = @landerPic.height
    @lw = @landerPic.width
    @lm = 1.0  # in kilos
    @org_vx = @lvx = 0.0 
    @org_vy = @lvy = 0.0 

    #Math constants
    @angle = 0.0
    @omega = 0.0
    @torque = 0.0
    @i = (1.0/12)*@lm*(@lw**2 + @lh**2)
    
    #Thrusters
    @throttle = 0.0
    @max_thrust = 0.05
    @side_force = 5.0
    @org_grav = @gravity = 0.01    
  end

  def update(plate)
    @distance_y = @ly - plate.py
    @distance_y = @distance_y.abs

    @distance_x = @lx-plate.px
    @distance_x = @distance_x.abs

    #If the lander has landed on the landing plate
    if @distance_y <= 65 && @distance_x <= 175
      @lvy = @gravity = @omega = 0
      @lander.n += 0.1
      if @lvx > 1
        @lvx = @lvx / @n 
      elsif @lvx <= 1
        @lvx = 0
      end
      @lock = true
    else
      @n=0
      @lock = false
      @gravity = @org_grav
    end

    #Thrusters
    if Gosu.button_down?(Gosu::KB_W)
      @throttle += 1.0 
    elsif Gosu.button_down?(Gosu::KB_S)
      @throttle -= 10.0 
    else
      @throttle -= 1.5
    end
    
    @throttle = @throttle.clamp(0.0, 100.0)

    @thrust = (@throttle / 100.0) * @max_thrust * @lm

    #Moveset
    @ax = Gosu.offset_x(@angle, @thrust) / @lm
    @ay = Gosu.offset_y(@angle, @thrust) / @lm + @gravity
    
    @lvx += @ax
    @lvy += @ay
    @lx += @lvx
    @ly += @lvy
    
    @speed = @lvx + @lvy
    @speed = @speed.abs
    
    #Side thrusters
    @torque = 0.0
    @torque += @side_force * (@lw/2.0) if Gosu.button_down?(Gosu::KB_D)
    @torque -= @side_force * (@lw/2.0) if Gosu.button_down?(Gosu::KB_A)

    @alpha = @torque/@i
    @omega += @alpha
    @omega *=  0.98
    @angle += @omega

    @angle %= 360
  end
  
  def draw
    @landerPic.draw_rot(@lx,@ly,z=1,@angle,center_x=0.5,center_y=0.5,scale_x=1,scale_y=1)
  end

  def reset
    #Position
    @lx = @org_x
    @ly = @org_y
    
    #Velocity
    @lvx = @org_vx
    @lvy = @org_vy
    
    #Facing angle and angular velocity (omega)
    @angle = 0
    @omega = 0

    #Original variables for Reset
    @org_x = @lx = @width/2
    @org_y = @ly = @height/2 #+ @height/5
    @org_vx = @lvx = 0.0 
    @org_vy = @lvy = 0.0 
    
    #Variables used to initialize lock when the lander is sitting on the landing plate
    @lock = false
    @n = 1
  end
end

class LandingPlate
  attr_reader :width, :height, :px, :py, :platePic
  def initialize
    @width = 1000
    @height = 500
    @platePic = Gosu::Image.new("media/img/plate.png")
    @px = @width/2
    @py = @height-(@height/16.666666666666)
    @floor_height = 50
  end
end

class Game < Gosu::Window
  def initialize
    @lander = Lander.new
    @plate = LandingPlate.new

    @width = @plate.width
    @height = @plate.height
    #====================#
    super(@width,@height)
    self.caption = "Lunar Lander"
    @background = Gosu::Image.new("media/img/skybox-space-nebula.png")
    @font = Gosu::Font.new(24)
  end

  def update
    @lander.update(@plate)

    #Reset and turning off the game
    @lander.reset if Gosu.button_down?(Gosu::KB_R)
    close if Gosu.button_down?(Gosu::KB_ESCAPE)
  end
  
  def draw
    @lander.draw

    @base = 10
    @mult = 28
    @background.draw(0,0)
    @plate.platePic.draw_rot(@plate.px,@plate.py,z=1,center_x=0.5,center_y=0.5)
    @font.draw_text("Angle: #{@angle.round(2)}°", 10, @base, 10)
    @font.draw_text("Lock: #{@lock}", 10, @base+@mult,10)
    @font.draw_text("Rotation speed: #{(@omega * 60).round(2)} °/s", 10, @base+@mult*2, 10)
    @font.draw_text("Thruster: #{@throttle.round(2)}% = #{@speed.round(2)}", 10, @base+@mult*3, 10)
    @font.draw_text("", 10, @base+@mult*4, 10)
    @font.draw_text("Lander position:", 10, @base+@mult*5, 10)
    @font.draw_text("X= #{@lx.round(2)}", 10, @base+@mult*6, 10)
    @font.draw_text("Y= #{@ly.round(2)}", 10, @base+@mult*7, 10)
    @font.draw_text("", 10, @base+@mult*8, 10)
    @font.draw_text("Landing plate position:", 10, @base+@mult*9, 10)
    @font.draw_text("X= #{@px.round(2)}", 10, @base+@mult*10, 10)
    @font.draw_text("Y= #{@py.round(2)}", 10, @base+@mult*11, 10)
    @font.draw_text("Distancer_x: #{@distance_x.round(2)}", 10, @base+@mult*12, 10)
    @font.draw_text("Distancer_y: #{@distance_y.round(2)}", 10, @base+@mult*13, 10)
    @font.draw_text("N: #{@n}", 10, @base+@mult*14, 10)
  end
end

Game.new.show