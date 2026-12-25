package  Uart_classes ;

  //=========================================================
  // Import enum_pkg
  //=========================================================
  import enum_pkg::* ;

  //=========================================================
  // Stimulus class
  //=========================================================
  class stimulus ;
    logic         rst_n ;
    logic         tx_start ;

    rand logic  [7:0]  data_in ;
         logic         parity_en ;     // 1 = enable parity
         logic         even_parity ;   // 1 = even, 0 = odd

    rand Parity_Config  parity_mode ; 

    /*============================== data_in constraint ==============================*/
    constraint data_in_c
      { 
         data_in inside {[0:255]};
      }

    /*============================== parity_mode constraint ==============================*/
    constraint parity_mode_c
      { 
         parity_mode dist {ODD:=35 , EVEN:=35 , NO_PARITY:=30};
      }

    /*============================== Pre Randomize ==============================*/
    function void pre_randomize();
      $display("================================================== Before Randomization ==================================================");
      $display("tx_start = %b , data_in = %b , parity_mode = %s , parity_en = %b , even_parity = %b",tx_start,data_in,parity_mode,parity_en,even_parity);
    endfunction:pre_randomize

    /*============================== Post Randomize ==============================*/
    function void post_randomize();
      case(parity_mode)
        ODD:begin parity_en = 1 ; even_parity = 0 ; end
        EVEN:begin parity_en = 1 ; even_parity = 1 ; end
        NO_PARITY:begin parity_en = 0 ; even_parity = 0 ; end
      endcase
      $display("================================================== After Randomization ==================================================");
      $display("tx_start = %b , data_in = %b , parity_mode = %s , parity_en = %b , even_parity = %b",tx_start,data_in,parity_mode.name(),parity_en,even_parity);
    endfunction:post_randomize

  endclass
  
  //=========================================================
  // Uart coverage class
  //=========================================================
  class Uart_Coverage ;

  //=========================================================
  // Class member - object from stimulus class
  //========================================================= 
  stimulus pkt ;
 
  //=========================================================
  // Covergroup
  //========================================================= 
  covergroup Uart_cg ;

    //=========================================================
    // 3. data_in Coverpoint - Range Bins
    //========================================================= 
    cp_data_in : coverpoint pkt.data_in {
                                         bins data_in0 = {0};
                                         bins data_in_1_to_254 [] = {[1:254]} ; 
                                         bins data_in255 = {255} ;     
                                        }

    //=========================================================
    // 4. parity_en Coverpoint - User Defined Bins
    //========================================================= 
    cp_parity_en : coverpoint pkt.parity_en {
                                             bins disable_parity = {0} ; 
                                             bins enable_parity = {1} ;     
                                            }

    //=========================================================
    // 5. even_parity Coverpoint - User Defined Bins
    //========================================================= 
    cp_even_parity : coverpoint pkt.even_parity {
                                                 bins parity_odd = {0} ; 
                                                 bins parity_even = {1} ;     
                                                }
    //=========================================================
    // 6. Cross coverage between parity_en && even_parity signal
    //========================================================= 
    cp_cross_parity : cross cp_parity_en , cp_even_parity {
                                                           bins ODD = binsof(cp_parity_en.enable_parity) && binsof(cp_even_parity.parity_odd) ; 
                                                           bins EVEN = binsof(cp_parity_en.enable_parity) && binsof(cp_even_parity.parity_even) ; 
                                                           ignore_bins disable_cross = binsof(cp_parity_en.disable_parity);
                                                          }

   
    //=========================================================
    // 7. Cross coverage between parity_en && data_in
    //========================================================= 
    cp_parity_en_x_data_in : cross cp_parity_en , cp_data_in ;

    //=========================================================
    // 8. Cross coverage between even_parity signal && data_in
    //========================================================= 
    cp_even_parity_x_data_in : cross cp_even_parity , cp_data_in ;

  endgroup

  //=========================================================
  // Constructor
  //========================================================= 
  function new (ref stimulus st);
    pkt = st ;
    Uart_cg = new();
  endfunction
    
endclass
endpackage
  

