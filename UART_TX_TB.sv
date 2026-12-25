/*============================== Import enum_pkg ==============================*/
import enum_pkg::* ;

/*============================== Include Stimulus_class ==============================*/
import Uart_classes::* ;

module Uart_TX_TB ();
  logic             clk          ;
  logic             rst_n        ;
  logic             tx_start     ;
  logic    [7:0]    data_in      ;
  logic             parity_en    ;    // 1 = enable parity
  logic             even_parity  ;    // 1 = even, 0 = odd
  logic             tx           ;
  logic             tx_busy      ;

/*============================== DUT instantiation ==============================*/
  uart_tx DUT(.*);

/*============================== Variables declaration ==============================*/
logic actual_q[$] ;
logic expected_q[$] ;

int passed_tests;
int failed_tests;

/*============================== CLK generation ==============================*/
parameter time clk_period = 10ns ;

initial
  begin
       clk = 0;
       forever #(clk_period/2)
       clk = ~clk;
  end

/*============================== Stimulus Object declaration ==============================*/
stimulus stim ;
Uart_Coverage cg ;

/*============================== RST (active low) task ==============================*/
task apply_reset();
  @(posedge clk);
  rst_n = 1 ;

  @(posedge clk);
  rst_n = 0 ;
  tx_start  = 0 ;
  data_in = 0 ;
  parity_en = 0 ;
  even_parity = 0 ;
  
  @(posedge clk);
  rst_n = 1 ;
endtask

/*============================== Delete actual and expected queues task ==============================*/
task automatic delete_queues(ref logic expected_q[$] , ref logic actual_q[$]);
  expected_q.delete();
  actual_q.delete();  
endtask

/*============================== Generate stimulus task ==============================*/
task automatic generate_stimulus(ref stimulus stim);
  assert(stim.randomize())
  else $fatal("!!!!!!!!!!Randomization Failed!!!!!!!!!!");
  cg.Uart_cg.sample();
endtask

/*============================== Golden model task ==============================*/
task automatic golden_model(ref logic expected_q[$] , const ref stimulus stim);
  if(stim.parity_en && stim.even_parity)
    begin
         expected_q.push_back(0) ;
         for(int i = 0 ; i < 8 ; i++)
           begin
                expected_q.push_back(stim.data_in[i]) ;
           end
         expected_q.push_back(^stim.data_in) ;
         expected_q.push_back(1) ;
    end
  else if(stim.parity_en && !stim.even_parity)
    begin
         expected_q.push_back(0) ;
         for(int i = 0 ; i < 8 ; i++)
           begin
                expected_q.push_back(stim.data_in[i]) ;
           end
         expected_q.push_back(~(^stim.data_in)) ;
         expected_q.push_back(1) ;
    end
  else
    begin
         expected_q.push_back(0) ;
         for(int i = 0 ; i < 8 ; i++)
           begin
                expected_q.push_back(stim.data_in[i]) ;
           end
         expected_q.push_back(1) ;
    end
  
endtask

/*============================== Drive task ==============================*/
task automatic drive(const ref stimulus stim);
  @(negedge clk);
  data_in = stim.data_in ;
  tx_start = 1 ;
  parity_en = stim.parity_en ;
  even_parity = stim.even_parity ;
 
  @(negedge clk);
  tx_start = 0 ;

  @(negedge clk);
  collect_output(actual_q); 

  repeat(8)
    begin
         @(negedge clk);
         collect_output(actual_q);
    end
  
  if(parity_en)
    begin
         @(negedge clk);
         collect_output(actual_q);
    end

  @(negedge clk);
  collect_output(actual_q);
endtask

/*============================== Collect output data task ==============================*/
task automatic collect_output(ref logic actual_q[$]);
  actual_q.push_back(tx);
endtask

/*============================== Checker data task ==============================*/
task automatic check_result(const ref logic expected_q[$] ,const ref logic actual_q[$]);
  
  if(expected_q.size() == actual_q.size())
    begin
         if(actual_q == expected_q)
           begin
                passed_tests++;
                $display("TEST[%0d],Passed Transaction",passed_tests);
                $display("expected_q = %p , actual_q = %p",expected_q,actual_q);
           end
         else
           begin
                failed_tests++;
                $display("TEST[%0d],Failed Transaction",failed_tests);
                if(actual_q[0]!=expected_q[0])
                  begin
                       $display("!!!!!!!!!!ERROR in start bit!!!!!!!!!!");
                       $display("expected_q[0] = %b , actual_q[0] = %b",expected_q[0],actual_q[0]);
                  end  

                for(int i = 1 ; i < 9 ; i++)
                  begin
                      if(actual_q[i]!=expected_q[i])
                        begin
                             $display("!!!!!!!!!!ERROR in data bits!!!!!!!!!!");
                             $display("expected_q[%0d] = %b , actual_q[%0d] = %b",i,expected_q[i],i,actual_q[i]);
                        end
                  end
            
                if(parity_en)
                  begin
                       if(actual_q[9]!=expected_q[9])
                         begin
                              $display("!!!!!!!!!!ERROR in parity bit!!!!!!!!!!");
                              $display("expected_q[9] = %b , actual_q[9] = %b",expected_q[9],actual_q[9]);
                         end
                      if(actual_q[10]!=expected_q[10])
                        begin
                             $display("!!!!!!!!!!ERROR in stop bit!!!!!!!!!!");
                             $display("expected_q[10] = %b , actual_q[10] = %b",expected_q[10],actual_q[10]);
                        end
                  end
                else
                  begin
                       if(actual_q[9]!=expected_q[9])
                         begin
                              $display("!!!!!!!!!!ERROR in stop bit!!!!!!!!!!");
                              $display("expected_q[9] = %b , actual_q[9] = %b",expected_q[9],actual_q[9]);
                         end
                  end                    
           end
    end
  else
    begin
         $display("expectd_q size = %0d , actual_q size = %0d", expected_q.size() , actual_q.size());
         $fatal(1,"Size missmatch between expected_q & actual_q");
    end 
endtask

initial
  begin
       stim = new();
       cg = new(stim);
       apply_reset();
       repeat(6000)
         begin
              delete_queues(expected_q , actual_q);
              generate_stimulus(stim);
              golden_model(expected_q , stim);
              drive(stim);
              check_result(expected_q ,actual_q);
         end
       $display("========== TEST SUMMARY ==========");
       $display("Total Tests  : %0d", passed_tests+failed_tests);
       $display("Passed Tests : %0d", passed_tests);
       $display("Failed Tests : %0d", failed_tests);

       if (failed_tests == 0)
         begin
              $display("STATUS : ALL TESTS PASSED");
         end        
       else
         begin
              $display("STATUS : SOME TESTS FAILED");
         end
        
       $display("==================================");

       #(10*clk_period);
       $finish;
  end
endmodule

