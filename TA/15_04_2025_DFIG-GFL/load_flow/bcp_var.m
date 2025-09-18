% m file bcp_var()   
global svolt stheta;
global pi jay deg_rad rad_deg h_to_m d_to_D omega_syn nlp nlq;
global df_dx df_dy dg_dx dg_dy dg_dy_facts df_dz dg_dz dh_dx dh_dy dh_dz;
global f g h g_facts;
global zeta hertz;
global PL0 QL0 VL0 system_base_mva;
global Y 
global con_cty bus_trc series_fact_cty fact_loc con_cty_fact con_cty_base series_fact_cty_base;
global fact_loc_data1 fact_loc_data2 fact_loc_data3 fact_loc_data4;
global nst nal nb bus_id bus_eq sw_con;
global sig_id;
global h_step nstep tot_step simstpno disinput;
global bus_volt bus_ang;

% variable machine exc and PSS
global nm nms nexc npss
global mac_con exc_con pss_con;
global mac_id mac_eq; 
global pot_sub pot_twoone pot_tra pot_fld pot_em pot_pss pot_exdc pot_exst pot_exst2 pot_exst3 pot_exst4 pot_exdc1; 
global delta omega;
global eq_dash ed_dash psid psiq e_dash ed_ddash eq_ddash;  
global efd vr rf vtr vA;
global pss_x;
global vref tm wref;
global vq vd iqm idm;
global mac_ang mac_omega mac_eqd mac_edd mac_psid mac_psiq mac_edash mac_eddd mac_eqdd;
global mac_vd mac_vq mac_curd mac_curq;
global exc_efd exc_vr exc_rf exc_vtr exc_vA;
global mac_pssx;

% variable load static and dynamic
global volt_load theta_load nl nls nld; 
global pot_ind;
global load_con lwd_id lwd_eq;
global load_volt theta_load ; 

% variable SMES devices
global nsms npdc nqdc nsms_odc
global smes_loc sms_no sms_id pdc_id qdc_id sms_odc_id;
global sms_eq pdc_eq qdc_eq sms_odc_eq;
global smes_con pdc_con sms_odc_con qdc_con;
global g_sms dg_dy_sms;
global psm qsm psmc qsmc qsmt;
global gsmr bsmr gsm bsm;
global psm_ref qsm_ref vsm_ref pdc_ref qdc_ref sms_odc_refp sms_odc_refq ;
global pdc_x1 pdc_x2 pdc_x3 pdc_x4 pdc_x5 pdc_x6 pdc_x;
global qdc_x1 qdc_x2 qdc_x3 qdc_x4 qdc_x5 qdc_x6 qdc_x;
global sms_odc_x;
global pot_sms pot_pdc pot_qdc pot_sms_odc; 
global sm_psm sm_qsm sm_psmc sm_qsmc sm_qsmt sm_pdcx sm_qdcx;
global sm_odcx1 sm_odcx2 sm_odcx3 sm_odcx4 sm_odcx5;

% Variable UPFC devices
global nupfc nupfc_odc upfc_con upfc_bs upfc_odc_con; 
global upfc_loc upfc_no upfc_id upfc_odc_id upfc_eq upfc_odc_eq;
global pot_upfc pot_upfc_odc upfc_r_gama;
global g_upfc dg_dy_upfc;
global upfc_ref_r upfc_ref_gama upfc_odc_refp upfc_odc_refq;
global upfc_r upfc_g upfc_odc_x;
global supfc_r supfc_g;
global supfc_odcx1 supfc_odcx2 supfc_odcx3 supfc_odc_x;

% Variable CPS 
global ncps ncps_odc cps_con cps_bs cps_odc_con;
global cps_loc cps_no cps_id cps_odc_id cps_eq cps_odc_eq;
global pot_cps pot_cps_odc cps_phi;
global g_cps dg_dy_cps;
global cps_ref_phi cps_odc_ref;
global cps_phi cps_pline cps_odc_x;
global scps_phi scps_pline;
global scps_odcx1 scps_odcx2 scps_odcx3 scps_odc_x;

% Controllable series capacitor (CSC)
global ncsc ncsc_odc csc_bs csc_con csc_odc_con;
global csc_loc csc_no csc_id csc_odc_id csc_eq csc_odc_eq;
global pot_csc pot_csc_odc;
global g_csc dg_dy_csc;
global csc_ref_pline csc_ref_kc csc_odc_ref;
global csc_kc csc_pline;
global csc_odc_x;
global scsc_kc scsc_pline;
global scsc_odcx1 scsc_odcx2 scsc_odcx3 scsc_odc_x;

% Static Var Compensator (SVC)
global nsvc nsvc_odc svc_con svc_odc_con;
global svc_loc svc_no svc_id svc_odc_id svc_eq svc_odc_eq;
global pot_svc pot_svc_odc;
global g_svc dg_dy_svc;
global svc_ref_pline svc_ref_vt svc_ref_bsvc svc_odc_ref;
global svc_bsvc svc_vr svc_vt;
global svc_odc_x;
global ssvc_bsvc ssvc_pline ssvc_vr ssvc_vt;
global ssvc_odcx1 ssvc_odcx2 ssvc_odcx3 ssvc_odc_x;

% Static Synchronous Series Compensator (SSSC)
global nsssc nsssc_odc sssc_con sssc_odc_con;
global sssc_loc sssc_no sssc_id sssc_odc_id sssc_eq sssc_odc_eq;
global pot_sssc pot_sssc_odc;
global g_sssc dg_dy_sssc;
global sssc_ref_pline sssc_ref_vq sssc_odc_ref;
global sssc_vq sssc_pline;
global sssc_odc_x;
global ssssc_vq ssssc_pline;
global ssssc_odcx1 ssssc_odcx2 ssssc_odcx3 ssssc_odc_x;

% Variable Static Synchronous Series Converter with Energy Storage (SSSCES) devices
global nsssces nsssces_odc sssces_con sssces_bs sssces_odc_con; 
global sssces_loc sssces_no sssces_id sssces_odc_id sssces_eq sssces_odc_eq;
global pot_sssces pot_sssces_odc sssces_r_gama;
global g_sssces dg_dy_sssces;
global sssces_ref_r sssces_ref_gama sssces_odc_refp sssces_odc_refq;
global sssces_r sssces_g sssces_odc_x;
global ssssces_r ssssces_g;
global ssssces_odcx1 ssssces_odcx2 ssssces_odcx3 ssssces_odc_x;

% Static Compensator (STATCOM)
global nstatcom nstatcom_odc statcom_con statcom_odc_con statcom_bs;
global statcom_loc statcom_no statcom_id statcom_odc_id statcom_eq statcom_odc_eq;
global pot_statcom pot_statcom_odc;
global g_statcom dg_dy_statcom;
global statcom_ref_pline statcom_ref_vt statcom_ref_vstat statcom_odc_ref;
global statcom_vstat statcom_vr statcom_vt;
global statcom_odc_x;
global sstatcom_vstat sstatcom_pline sstatcom_vr sstatcom_vt;
global sstatcom_odcx1 sstatcom_odcx2 sstatcom_odcx3 sstatcom_odc_x;

return