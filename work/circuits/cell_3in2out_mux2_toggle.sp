* Target Cell: cell_3in2out_mux2_toggle
* ==============================================================================
* Shared Standard Cell Library (SKY130 1.8V)
* ==============================================================================
.subckt inv_min in out vdd vss
Xp out in vdd vdd sky130_fd_pr__pfet_01v8 L=0.15 W=1.00
Xn out in vss vss sky130_fd_pr__nfet_01v8 L=0.15 W=0.50
.ends inv_min

.subckt inv_weak in out vdd vss
Xp out in vdd vdd sky130_fd_pr__pfet_01v8 L=0.80 W=0.42
Xn out in vss vss sky130_fd_pr__nfet_01v8 L=0.80 W=0.42
.ends inv_weak

.subckt inv_drv in out vdd vss
Xp out in vdd vdd sky130_fd_pr__pfet_01v8 L=0.15 W=4.80
Xn out in vss vss sky130_fd_pr__nfet_01v8 L=0.15 W=2.40
.ends inv_drv

.subckt buf_drv in out vdd vss
X1 in mid vdd vss inv_min
X2 mid out vdd vss inv_drv
.ends buf_drv

.subckt nand2 a b out vdd vss
Xp1 out a vdd vdd sky130_fd_pr__pfet_01v8 L=0.15 W=1.00
Xp2 out b vdd vdd sky130_fd_pr__pfet_01v8 L=0.15 W=1.00
Xn1 out a n1  vss sky130_fd_pr__nfet_01v8 L=0.15 W=1.00
Xn2 n1  b vss vss sky130_fd_pr__nfet_01v8 L=0.15 W=1.00
.ends nand2

.subckt nor2 a b out vdd vss
Xp1 n1  a vdd vdd sky130_fd_pr__pfet_01v8 L=0.15 W=2.00
Xp2 out b n1  vdd sky130_fd_pr__pfet_01v8 L=0.15 W=2.00
Xn1 out a vss vss sky130_fd_pr__nfet_01v8 L=0.15 W=0.50
Xn2 out b vss vss sky130_fd_pr__nfet_01v8 L=0.15 W=0.50
.ends nor2

.subckt and2 a b out vdd vss
X1 a b yb vdd vss nand2
X2 yb out vdd vss inv_min
.ends and2

.subckt and3 a b c out vdd vss
X1 a b ab vdd vss and2
X2 ab c out vdd vss and2
.ends and3

.subckt and4 a b c d out vdd vss
X1 a b ab vdd vss and2
X2 c d cd vdd vss and2
X3 ab cd out vdd vss and2
.ends and4

.subckt or2 a b out vdd vss
X1 a b yb vdd vss nor2
X2 yb out vdd vss inv_min
.ends or2

* [핵심] 6-Transistor 전송 게이트 기반 초소형 XOR (16T -> 6T 절감)
*  - b=0 (bb=1): TG가 열려 a 통과
*  - b=1 (bb=0): 상보 트랜지스터가 활성화되어 ~a 출력
.subckt xor2_compact a b out vdd vss
Xp_inv bb b  vdd vdd sky130_fd_pr__pfet_01v8 L=0.15 W=1.20
Xn_inv bb b  vss vss sky130_fd_pr__nfet_01v8 L=0.15 W=0.60
Xn_tg  a  bb out vss sky130_fd_pr__nfet_01v8 L=0.15 W=1.50
Xp_tg  a  b  out vdd sky130_fd_pr__pfet_01v8 L=0.15 W=3.00
Xp_fb  out a b   vdd sky130_fd_pr__pfet_01v8 L=0.15 W=3.00
Xn_fb  out a bb  vss sky130_fd_pr__nfet_01v8 L=0.15 W=1.50
.ends xor2_compact

* Tri-State 피드백 정적 래치 (1.8V 풀스윙 최적화 사이징 적용)
.subckt static_sr_latch set_d set_en clr rst_n q vdd vss
Xir     rst_n rst vdd vss inv_min
Xor_c   clr rst total_clr vdd vss or2
Xiclr   total_clr total_clrb vdd vss inv_min
Xand_tg set_en total_clrb tg_en vdd vss and2
Xitg    tg_en tgb vdd vss inv_min

Xtgn    set_d tg_en lat_n vss sky130_fd_pr__nfet_01v8 L=0.15 W=2.40
Xtgp    set_d tgb   lat_n vdd sky130_fd_pr__pfet_01v8 L=0.15 W=4.80
Xlrst   lat_n total_clr vss vss sky130_fd_pr__nfet_01v8 L=0.15 W=2.40

Xk1     lat_n lat_b vdd vss inv_min
Xkp_fb  n_fb  lat_b vdd vdd sky130_fd_pr__pfet_01v8 L=1.00 W=0.60
Xkp_en  lat_n tg_en n_fb vdd sky130_fd_pr__pfet_01v8 L=1.00 W=0.60
Xkn_en  lat_n tgb   n_fn vss sky130_fd_pr__nfet_01v8 L=1.00 W=0.42
Xkn_fb  n_fn  lat_b vss vss sky130_fd_pr__nfet_01v8 L=1.00 W=0.42

Xbuf1   lat_n q_b   vdd vss inv_min
Xbuf2   q_b   q     vdd vss inv_min
.ends static_sr_latch

* True-Bypass 융합형 M-S 플립플롭 코어
.subckt fused_tg_byp_dff d_in clk clk_b u_run u_run_b b_pass b_pass_b rst_n q_core vdd vss
Xir rst_n rst vdd vss inv_min
Xtgn_mr d_in  u_run   m_mid vss sky130_fd_pr__nfet_01v8 L=0.15 W=2.40
Xtgp_mr d_in  u_run_b m_mid vdd sky130_fd_pr__pfet_01v8 L=0.15 W=4.80
Xtgn_mc m_mid clk_b   m_lat vss sky130_fd_pr__nfet_01v8 L=0.15 W=2.40
Xtgp_mc m_mid clk     m_lat vdd sky130_fd_pr__pfet_01v8 L=0.15 W=4.80
Xmrst  m_lat rst  vss vss sky130_fd_pr__nfet_01v8 L=0.15 W=2.40
Xmk1   m_lat m_b  vdd vss inv_weak
Xmk2   m_b   m_lat vdd vss inv_weak
Xmbuf1 m_lat m_qb vdd vss inv_min
Xmbuf2 m_qb  m_q  vdd vss inv_min
Xtgn_sr m_q   u_run   s_mid vss sky130_fd_pr__nfet_01v8 L=0.15 W=2.40
Xtgp_sr m_q   u_run_b s_mid vdd sky130_fd_pr__pfet_01v8 L=0.15 W=4.80
Xtgn_sc s_mid clk     s_lat vss sky130_fd_pr__nfet_01v8 L=0.15 W=2.40
Xtgp_sc s_mid clk_b   s_lat vdd sky130_fd_pr__pfet_01v8 L=0.15 W=4.80
Xsrst  s_lat rst  vss vss sky130_fd_pr__nfet_01v8 L=0.15 W=2.40
Xsk1   s_lat s_qb vdd vss inv_weak
Xsk2   s_qb  s_lat vdd vss inv_weak
Xbuf1  s_lat q_ffb vdd vss inv_min
Xbuf2  q_ffb q_ff  vdd vss inv_min
Xtgn_ff  q_ff b_pass_b q_core vss sky130_fd_pr__nfet_01v8 L=0.15 W=2.40
Xtgp_ff  q_ff b_pass   q_core vdd sky130_fd_pr__pfet_01v8 L=0.15 W=4.80
Xtgn_byp d_in b_pass   q_core vss sky130_fd_pr__nfet_01v8 L=0.15 W=2.40
Xtgp_byp d_in b_pass_b q_core vdd sky130_fd_pr__pfet_01v8 L=0.15 W=4.80
.ends fused_tg_byp_dff

* ==============================================================================
* Top Cell Definition: cell_3in2out_mux2_toggle
* ==============================================================================
* =========================================================================
* Part 2: Diet 3-In / 2-Out Special Cell with Union Latch Broadcast Control
* =========================================================================
.subckt cell_3in_union_special din_a din_b din_c dout1 dout2
+ clk rst_n en cm0 cm1 cm2 cm3 cm4 cm5 cm6 lm0 lm1 lm2 union_mon vdd vss

Xinv6 cm6 cm6_b vdd vss inv_min
Xinv5 cm5 cm5_b vdd vss inv_min
Xinv4 cm4 cm4_b vdd vss inv_min
Xinv3 cm3 cm3_b vdd vss inv_min
Xinv2 cm2 cm2_b vdd vss inv_min
Xinv1 cm1 cm1_b vdd vss inv_min
Xinv0 cm0 cm0_b vdd vss inv_min
Xinve en  en_b  vdd vss inv_min
Xiclk clk clk_b vdd vss inv_min

* 1. 대칭 프리디코딩 (com_mask[6:0])
Xnor_gcmd cm3 cm2 g_cmd vdd vss nor2
Xand_gbyp cm3 cm2 g_byp vdd vss and2
Xnor_lo00 cm1 cm0 lo_00 vdd vss nor2
Xand_lo01 cm1_b cm0 lo_01 vdd vss and2
Xand_lo10 cm1 cm0_b lo_10 vdd vss and2
Xand_lo11 cm1 cm0 lo_11 vdd vss and2

Xnor_hi45 cm4 cm5 hi_00_45 vdd vss nor2
Xand_hi0  hi_00_45 cm6_b hi_000 vdd vss and2
Xand_hi1  cm4 cm5 cm6 hi_111 vdd vss and3

* 2. EN=0(en_b) 기반 설정 및 리셋
Xand_rcfg en_b hi_000 g_cmd lo_00 r_cfg vdd vss and4
Xand_byps en_b g_byp lo_01 byp_set vdd vss and3
Xlat_byp  vdd byp_set r_cfg rst_n m_byps vdd vss static_sr_latch

* 3. [다이어트] 불필요한 buf_drv 3개 제거 후 래치 직결
*    - 조건: en==0 && com_mask[6:0]==1111111
Xand_cfg_we en_b hi_111 g_byp lo_11 cfg_we vdd vss and4

Xlat_op1   lm0 cfg_we r_cfg rst_n op1_lat   vdd vss static_sr_latch
Xlat_op2   lm1 cfg_we r_cfg rst_n op2_lat   vdd vss static_sr_latch
Xlat_union lm2 cfg_we r_cfg rst_n union_lat vdd vss static_sr_latch
Xinv_ul    union_lat union_lat_b vdd vss inv_min
Xbuf_umon  union_lat union_mon   vdd vss buf_drv

* 4. 2단계 연산기 코어 (OP1 -> OP2)
Xxor_op1 din_a din_b y1_raw vdd vss xor2
Xtog_op1 y1_raw op1_lat y1 vdd vss xor2

Xand_op2 y1 din_c y2_raw vdd vss and2
Xtog_op2 y2_raw op2_lat y2 vdd vss xor2

* 5. [다이어트] UNION=1 시 앞단 코어 FF(Xcore1) 클럭/데이터 진입 차단 (저전력)
Xand_urun en hi_000 g_cmd lo_10 u_run vdd vss and4
Xinv_urun u_run u_run_b vdd vss inv_min

Xand_u1   u_run union_lat_b u_run_1 vdd vss and2
Xinv_u1   u_run_1 u_run_1b vdd vss inv_min

Xand_bpas en m_byps b_pass vdd vss and2
Xinv_bpas b_pass b_pass_b vdd vss inv_min

Xcore1 y1 clk clk_b u_run_1 u_run_1b b_pass b_pass_b rst_n q1_core vdd vss fused_tg_byp_dff
Xcore2 y2 clk clk_b u_run   u_run_b  b_pass b_pass_b rst_n q2_core vdd vss fused_tg_byp_dff

* 6. FF 출력단에서 Union 선택 (union_lat=0: Y1/Y2 분산, union_lat=1: Y2 Broadcast)
Xmux_out1 q1_core q2_core union_lat sel_o1 vdd vss mux2

Xor_out_en u_run b_pass out_active vdd vss or2
Xand_o1 sel_o1  out_active do1_raw vdd vss and2
Xand_o2 q2_core out_active do2_raw vdd vss and2

Xdrv_o1 do1_raw dout1 vdd vss buf_drv
Xdrv_o2 do2_raw dout2 vdd vss buf_drv
.ends cell_3in2out_mux2_toggle
