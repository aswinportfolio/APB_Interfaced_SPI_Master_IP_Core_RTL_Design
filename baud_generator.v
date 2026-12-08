module baud_generator (
    input             pclk,
    input             preset_n,
    input      [1:0]  spi_mode_i,
    input             spiswai_i,
    input             cpol_i,
    input             cpha_i,
    input             ss_i,
    input      [2:0]  sppr_i,
    input      [2:0]  spr_i,
    output reg        sclk_o,
    output reg        miso_receive_sclk_o,
    output reg        miso_receive_sclk0_o,
    output reg        mosi_send_sclk_o,
    output reg        mosi_send_sclk0_o,
    output wire [11:0] baudratedivisor_o
);

reg  [11:0] count_s;
reg  [11:0]count1_s;
wire        mode_enable;
wire        sclk_enable;
wire        enable_flags;
wire        pre_sclk;
wire [11:0] baudratedivisor;
assign baudratedivisor = ((sppr_i + 1)*(2**(spr_i + 1)));
assign baudratedivisor_o= baudratedivisor/2;
assign pre_sclk = cpol_i?1'b1:1'b0;
always@(posedge pclk or negedge preset_n)
  begin
    if(!preset_n)
      begin
        count_s<=12'b0;
        sclk_o <=pre_sclk;
      end
    else if((~ss_i) && (~spiswai_i) && (spi_mode_i == 2'b00 || spi_mode_i == 2'b01))
      begin
        if(count_s==(baudratedivisor/2 - 1'b1))
          begin
            count_s<=12'b0;
            sclk_o <=~sclk_o;
          end
        else
          count_s <= count_s+1'b1;
      end
    else
      begin
        sclk_o <= pre_sclk;
        count_s<=12'b0;
      end
  end

always@(posedge pclk or negedge preset_n)
  begin
    if(!preset_n)
      begin
        miso_receive_sclk_o <= 1'b0;
        miso_receive_sclk0_o <= 1'b0;
      end
    else
      begin
        if((!cpha_i && cpol_i)||(cpha_i && !cpol_i))
          begin
            if(sclk_o)
              if(count_s == (baudratedivisor/2-2'b01))
                miso_receive_sclk0_o <= 1'b1;
              else
                miso_receive_sclk0_o <= 1'b0;
            else
              miso_receive_sclk0_o <= 1'b0;
          end
        else
          begin
            if(~sclk_o)
	      if(count_s == (baudratedivisor/2-2'b01))
                miso_receive_sclk_o <= 1'b1;
              else
                miso_receive_sclk_o <= 1'b0;
            else
              miso_receive_sclk_o <= 1'b0;
          end
      end
  end

always@(posedge pclk or negedge preset_n)
  begin
    if(!preset_n)
      begin
        mosi_send_sclk0_o <= 1'b0;
        mosi_send_sclk_o  <= 1'b0;
      end
    else
      begin
        if((!cpha_i && cpol_i)||(cpha_i && !cpol_i))
          begin
            if(sclk_o)
              if(count_s == (baudratedivisor/2-2'b10))
                mosi_send_sclk0_o <= 1'b1;
              else
                mosi_send_sclk0_o <= 1'b0;
            else
              mosi_send_sclk0_o <= 1'b0;
          end
        else
          begin
            if(~sclk_o)
              if(count_s == (baudratedivisor/2-2'b10))
                mosi_send_sclk_o <= 1'b1;
              else
                mosi_send_sclk_o <= 1'b0;
            else
              mosi_send_sclk_o <= 1'b0;
          end
      end
    end
endmodule 