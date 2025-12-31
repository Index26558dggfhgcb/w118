%% [顶刊复现]Modeling and Optimization of Combined Heat and Power with Power-to-Gas and Carbon Capture System in Integrated Energy System
%Energy,SCI一区文章复现
%Powered by Denny Gavin Zhang

clc
clear
close all

%% 决策变量初始化
P_e1=sdpvar(1,24); %CHP的供电功率
P_e2=sdpvar(1,24); %CHP的供给P2G的功率
P_e3=sdpvar(1,24); %CHP的供给CCS的功率
P_h=sdpvar(1,24);  %CHP的输出热功率
P_gs=sdpvar(1,24); %P2G的产气功率
C_cc=sdpvar(1,24); %CCS的碳捕集量/P2G所用的二氧化碳量
P_mt=sdpvar(1,24); %微型燃气轮机的发电功率
P_mts=sdpvar(1,24); %微型燃气轮机的耗气功率
P_mth=sdpvar(1,24); %微型燃气轮机的产热功率
P_mtc=sdpvar(1,24); %微型燃气轮机的制冷功率
P_erc=sdpvar(1,24); %电制冷机的制冷功率
P_er=sdpvar(1,24); %电制冷机的耗电功率
P_wind=sdpvar(1,24);  %用于供电的风电出力
P_cwind=sdpvar(1,24); %弃风电量
P_pv=sdpvar(1,24); %用于供电的光电出力
P_cpv=sdpvar(1,24); %弃光电量
P_s=sdpvar(1,24);  %气源的供应上下限约束
%% 导入风光预测出力以及电热冷气负荷
Pre_wind=[37.07,38.69,37.65,36.5,30.61,15.59,10.39,7.85,8.77,13.28,13.97,16.4,15.47,17.21,13.63,15.13,16.05,14.66,17.21,17.55,18.48,31.072,36.61,36.38];
Pre_pv=[0,0,0,0,0,0.79,4.46,8.88,13.73,17.68,22.79,24.89,26.74,25.39,15.76,8.28,1,0,0,0,0,0,0,0];
P_pl=[35.57,35.78,37.015,37.079,42.86,45.059,45.275,46.066,47.22,46.13,47.92,48.29,50.23,47.21,46.35,48.10,52.36,54.26,55.208,55.099,53.46,41.93,36.17,35.11];
P_hl=[34.24,37.18,35.98,37.44,37.088,36.64,34.62,34.24,34.63,34.308,35.22,32.45,32.34,32.22,32.34,32.57,33.40,33.60,33.53,33.96,34.31,38.10,37.80,36.50];
P_cl=[16.402,16.402,15.414,16.341,16.286,16.175,15.285,15.362,18.549,20.269,22.225,24.257,24.254,24.062,22.399,17.295,16.511,16.325,15.308,16.395,16.395,16.202,15.204,16.287];
P_gl=[10.627,12.426,12.027,11.588,12.944,14.795,14.577,14.208,12.382,11.322,12.235,15.133,15.476,15.351,14.068,13.066,12.334,13.44,14.12,14.97,14.134,12.921,12.208,11.32];
%% 导入约束条件
C=[];
%带P2G和CCS的CHP运行约束
C=[C,
   10-P_e2-P_e3<=P_e1<=35-P_e2-P_e3, %CHP的供电功率约束
   0<=P_e2<=15, %P2G设备的耗电功率约束
   0<=P_e3<=10, %CCS设备的耗电功率约束
   (10-15-10)<=P_e1<=(35-0-0), %CHP的供电功率上下限约束,公式(11)
   0<=P_e1, %CHP的供电功率非负性约束
   0<=P_h<=40, %CHP的热功率上下限约束
   max((10-0.15*P_h-P_e2-P_e3),(0.85*(P_h-5)-P_e2-P_e3))<=P_e1<=35-0.20*P_h-P_e2-P_e3, %CHP的热电耦合约束
   max((-15-0.15*P_h),(0.85*(P_h-5)-15-10))<=P_e1<=35-0.20*P_h-0-0, %考虑P2G和CCS后的CHP的热电耦合约束
   (0.55/(1+0.5*1.02))*max((10-0.15*P_h-P_e1),(0.85*(P_h-5)-P_e1))<=P_gs<=(0.55/(1+0.5*1.02))*(35-0.20*P_h-P_e1), %产气功率上下限约束
   -20<=(P_e1(2:24)+P_e2(2:24)+P_e3(2:24))-(P_e1(1:23)+P_e2(1:23)+P_e3(1:23))<=20, %CHP的爬坡约束
   P_gs==0.55*P_e2, %P2G产气功率与耗电量约束 
   C_cc==1.02*P_e2, %P2G运行所需要的二氧化碳量与电功率约束
   P_e3==0.5*C_cc, %CCS的耗电量与碳捕集量约束
  ];
%CCS的最大碳捕集量
for t=1:24
    C=[C,C_cc(t)<=0.89*(P_e1(t)+P_e2(t)+P_e3(t)+0.15*P_h(t))+0.0017*(P_e1(t)+P_e2(t)+P_e3(t)+0.15*P_h(t))*(P_e1(t)+P_e2(t)+P_e3(t)+0.15*P_h(t))+26.15,];
end
%微型燃气轮机运行约束
C=[C,
   P_mt==0.6*P_mts, %微型燃气轮机发电量和耗气功率约束
   P_mth==0.95*1.9*P_mt*(1-0.6-0.05)/0.6, %微型燃气轮机的产热功率约束
   P_mtc==0.95*2.4*P_mt*(1-0.6-0.05)/0.6, %微型燃气轮机的产热功率约束
   5<=P_mt<=30, %微型燃气轮机的发电功率上下限约束
   -20<=P_mt(2:24)-P_mt(1:23)<=20, %微型燃气轮机的爬坡上下限约束
  ];
%电制冷机运行约束
C=[C,
   P_erc==3*P_er, %电制冷机的制冷功率和耗电功率约束
   0<=P_er<=4, %电制冷机的耗电功率上下限约束
  ];
%风光出力约束
C=[C,
   P_wind+P_cwind==Pre_wind, %包含弃风的功率约束
   P_wind>=0,P_cwind>=0, %非负性约束
   P_pv+P_cpv==Pre_pv, %包含弃光的功率约束
   P_pv>=0,P_cpv>=0, %非负性约束
  ];
%冷热电气功率平衡约束
C=[C,
   P_wind+P_pv+P_e1+P_mt==P_pl+P_er, %系统电功率平衡约束
   -0.1*P_hl<=P_h+P_mth-P_hl<=0.1*P_hl, %系统的热功率不平衡约束
   -0.1*P_cl<=P_erc+P_mtc-P_cl<=0.1*P_cl, %系统的冷功率不平衡约束
   P_gl+P_mts<=P_gs+P_s, %系统的气功率不平衡约束
   0<=P_s<=30, %气源的供气功率上下限约束
  ];
%% 设定目标函数
C3=13.29*sum(P_e1+P_e2+P_e3)+0.004*(P_e1+P_e2+P_e3)*((P_e1+P_e2+P_e3)')+39*24+22*sum(P_e2)+22*sum(P_e3); %CHP的总运行费用
%碳交易部分
E_co2=0.6*sum(P_e1+P_e2+P_e3+0.15*P_h)+0.0017*(P_e1+P_e2+P_e3+0.15*P_h)*(P_e1+P_e2+P_e3+0.15*P_h)'+26.15*24-sum(C_cc)+1.09*sum(P_mt);
E_0=0.798*sum(P_e1+P_e2+P_e3+P_mt+P_pv+P_wind);
C4=30*(E_co2-E_0); %系统的碳交易成本
C5=60*sum(P_mts); %微型燃气轮机的燃料成本
C6=120*sum(P_cwind); %弃风惩罚成本
C7=120*sum(P_cpv); %弃光惩罚成本
C8=26*sum(P_er); %电制冷机的运行成本
Obj=C3+C4+C5+C6+C7+C8; %系统总运行成本
%% 模型求解
ops=sdpsettings('solver','gurobi','verbose',2,'usex0',0); %因为涉及二次项约束,本问题为MIQCP,故用ipopt求解
result=optimize(C,Obj,ops);

if result.problem == 0 % problem =0 代表求解成功
else
    error('求解出错');
end
%% 结论输出
clc
P_pv=double(P_pv);P_wind=double(P_wind);E_co2=double(E_co2);Obj=double(Obj);
display(['---------------调度优化优化结果--------------']);
display(['二氧化碳排放量 : ', num2str(E_co2),' kg']);
display(['运行成本 : ', num2str(Obj),' $(USD)']);

for t=1:24
    cco(t)=0.6*(P_e1(t)+0.15*P_h(t))+0.0017*(P_e1(t)+0.15*P_h(t))*(P_e1(t)+0.15*P_h(t))'+26.15+1.09*(P_mt(t));
end
cco=value(cco);

for t=1:24
    cc0(t)=0.798*(P_e1(t)+P_e2(t)+P_e3(t)+P_mt(t)+P_pv(t)+P_wind(t));
end

for t=1:24
    s1(t)=13.29*(P_e1(t))+0.004*(P_e1(t))*((P_e1(t))')+39; %CHP的总运行费用
    s2(t)=60*(P_mts(t));
    s3(t)=120*(P_cwind(t));
    s4(t)=120*(P_cpv(t));
    s5(t)=26*(P_er(t));
    s6(t)=30*(cco(t)-cc0(t));
    sss(t)=s1(t)+s2(t)+s3(t)+s4(t)+s5(t)+s6(t);
end
sss=value(sss);

%IES中的电功率平衡
P_e1=double(P_e1);P_mt=double(P_mt);P_er=double(P_er);
for t=1:24
    Plot_Ele(1,t)=P_mt(t);
    Plot_Ele(2,t)=P_e1(t);
    Plot_Ele(3,t)=P_wind(t);
    Plot_Ele(4,t)=P_pv(t);
    Plot_Ele(5,t)=P_er(t);
end
Plot_Ele=Plot_Ele';
figure
h=bar(Plot_Ele,'stacked');
hold on
plot(P_pl,'g-o','LineWidth',1.5);
xlabel('时刻/h');
ylabel('电负荷/MW');
title('IES中的电功率平衡情况');
legend('微型燃气轮机','CHP','风电','光伏','电制冷','电负荷');
legend('boxoff');
box off
%IES中的热功率平衡
P_h=double(P_h);P_mth=double(P_mth);
for t=1:24
    Plot_Heat(1,t)=P_mth(t);
    Plot_Heat(2,t)=P_h(t);
end
Plot_Heat=Plot_Heat';
figure
h=bar(Plot_Heat,'stacked');
hold on
plot((P_h+P_mth),'g-o','LineWidth',1.5);
xlabel('时刻/h');
ylabel('热负荷/MW');
title('IES中的热功率平衡情况');
legend('微型燃气轮机','CHP','热负荷');
legend('boxoff');
box off
%IES中的气功率平衡
P_mts=double(P_mts);P_gs=double(P_gs);P_s=double(P_s);
for t=1:24
    Plot_Gas(1,t)=P_gs(t);
    Plot_Gas(2,t)=P_s(t);
    Plot_Gas(3,t)=P_mts(t);
end
Plot_Gas=Plot_Gas';
figure
h=bar(Plot_Gas,'stacked');
hold on
plot(P_gl,'g-o','LineWidth',1.5);
xlabel('时刻/h');
ylabel('气负荷/MW');
title('IES中的气功率平衡情况');
legend('P2G','气源','微型燃气轮机','气负荷');
legend('boxoff');
box off   
%IES中的冷功率平衡
P_erc=double(P_erc);P_mtc=double(P_mtc);
for t=1:24
    Plot_Cold(1,t)=P_mtc(t);
    Plot_Cold(2,t)=P_erc(t);
end
Plot_Cold=Plot_Cold';
figure
h=bar(Plot_Cold,'stacked');
hold on
plot((P_mtc+P_erc),'g-o','LineWidth',1.5);
xlabel('时刻/h');
ylabel('冷负荷/MW');
title('IES中的冷功率平衡情况');
legend('微型燃气轮机','CHP','冷负荷');
legend('boxoff');
box off
%IES中的P2G耗电量和CCS的碳捕集量
P_e2=double(P_e2);C_cc=double(C_cc);
figure
yyaxis left
h=bar(P_e2','stacked');
hold on
ylabel('电量/MW');
xlabel('时刻/h');
yyaxis right
plot(C_cc,'g-o','LineWidth',1.5);
ylabel('二氧化碳捕集量');
title('P2G耗电量与CCS的二氧化碳捕集量');
hold on
legend('P2G耗电量','CCS的二氧化碳捕集量');
legend('boxoff');
box off