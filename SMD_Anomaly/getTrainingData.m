%% Execute this file to collect training data for model identification


% Parameters: Model
a = .5;
b = .025;
d = .005;
g = .5;
n = 2;
x0=[60,50];
xref = [g/d;a/b]; % critical point

dt = 0.1;
disp('Here you go')
if exist('ONLY_TRAINING_LENGTH') == 0
    ONLY_TRAINING_LENGTH = 1;
end
if ONLY_TRAINING_LENGTH == 1
    % Training
    tspan=[0:dt:60*200];
    Ntrain = max(size(tspan))-60*100/dt;
else
    % Noise
    tspan=[0:dt:60*400];
    Ntrain = max(size(tspan))-60*100/dt;
end

options = odeset('RelTol',1e-10,'AbsTol',1e-10*ones(1,n));

switch InputSignalType
    case 'sine2'
        A = 2;
        forcing = @(x,t) [(A*(sin(1*t)+sin(.1*t))).^2];
        %[t,x]=ode45(@(t,x) lotkacontrol(t,x,forcing(x,t),a,b,d,g),tspan,x0,options);
        %u = forcing(0,tspan);

        anomalyPos = sort(randi([10 120],1,5));
        anomalyLength = randi([2 12],1,5);
        for jk = 1:size(anomalyPos,2)-1
            anomalyLength(jk) = min(anomalyPos(jk+1)-anomalyPos(jk),anomalyLength(jk))-1;
        end
        newX0 = x0;
        x = [];
        t = [];
        u = [];
        xN = [];
        tN = [];
        uN = [];
        for jk = 1:size(anomalyPos,2)
            g = 0.5;
            if(jk == 1)
                tspan = [0:dt:anomalyPos(jk)*200-dt];
            else
                tspan = [0:dt:(anomalyPos(jk)-anomalyPos(jk-1)-anomalyLength(jk-1))*200-dt];
            end
            [tN,xN]=ode45(@(t,x) lotkacontrol(t,x,forcing(x,t),a,b,d,g),tspan,newX0,options);
            uN = forcing(0,tspan);
    
            newX0 = xN(end,:);
            tspan=[0:dt:anomalyLength(jk)*200];
            g = 0.6;
            [tNN,xNN]=ode45(@(t,x) lotkacontrol(t,x,forcing(x,t),a,b,d,g),tspan,newX0,options);
            uNN = forcing(0,tspan);
            newX0 = xNN(end,:);
            x = [x; xN; xNN];
            u = [u; uN'; uNN'];
            t = [t; tN; tNN];

        end

        timeLeft = round(((120*200/dt - size(x,1))*dt)/200);
        tspan=[0:dt:timeLeft*200];
        g = 0.5;
        [tNN,xNN]=ode45(@(t,x) lotkacontrol(t,x,forcing(x,t),a,b,d,g),tspan,newX0,options);
        uNN = forcing(0,tspan);
        t = [t; tN; tNN];
        x = [x; xN; xNN];
        u = [u; uN'; uNN'];
        
    case 'chirp'
        A = 2;
        forcing = @(x,t) A*chirp(t,[],max(tspan),1.).^2;
        [t,x]=ode45(@(t,x) lotkacontrol(t,x,forcing(x,t),a,b,d,g),tspan,x0,options);
        u = forcing(0,tspan);
        
    case 'noise'
        vareps = 0.01; 
        Diff = @(t,x) [0; vareps];
        SDE = sde(@(t,x) lotkacontrol(t,x,0,a,b,d,g),Diff,'StartState',x0');
        rng(1,'twister')
        [x, t, u] = simByEuler(SDE, length(tspan), 'DeltaTime', dt);
        u = u';
        x = x(1:end-1,:); t = t(1:end-1);
    case 'prbs'
        A = 1; 
        taulim = [0.1 5];
        states = [-1 1];
        Nswitch = 300;
        forcing = @(x,t) A*prbs(taulim, Nswitch, states, t,0);
        
        [t,x]=ode45(@(t,x) lotkacontrol(t,x,forcing(x,t),a,b,d,g),tspan,x0,options);
        
        u = zeros(size(tspan));
        for i = 1:length(tspan)
            u(i) = forcing(0,tspan(i));
        end
        figure,plot(tspan,u)
        
    case 'sphs'
        Pf = 20;  % Fundamental period
        K = 8; 
        A = 5;

        forcing = @(x,t) A*sphs(Pf,K,t).^2;
        anomalyPos = sort(randi([10 120],1,5));
        anomalyLength = randi([2 12],1,5);
        for jk = 1:size(anomalyPos,2)-1
            anomalyLength(jk) = min(anomalyPos(jk+1)-anomalyPos(jk),anomalyLength(jk))-1;
        end
        newX0 = x0;
        x = [];
        t = [];
        u = [];
        for jk = 1:size(anomalyPos,2)
            b = 0.025;
            if(jk == 1)
                tspan = [0:dt:anomalyPos(jk)*200-dt];
            else
                tspan = [0:dt:(anomalyPos(jk)-anomalyPos(jk-1)-anomalyLength(jk-1))*200-dt];
            end
            [tN,xN]=ode45(@(t,x) lotkacontrol(t,x,forcing(x,t),a,b,d,g),tspan,newX0,options);
            uN = forcing(0,tspan);
    
            newX0 = xN(end,:);
            tspan=[0:dt:anomalyLength(jk)*200];
            b = 0.02;
            [tNN,xNN]=ode45(@(t,x) lotkacontrol(t,x,forcing(x,t),a,b,d,g),tspan,newX0,options);
            uNN = forcing(0,tspan);
            newX0 = xNN(end,:);
            x = [x; xN; xNN];
            u = [u; uN'; uNN'];
            t = [t; tN; tNN];

        end

        timeLeft = round(((120*200/dt - size(x,1))*dt)/200);
        tspan=[0:dt:timeLeft*200];
        b = 0.025;
        [tNN,xNN]=ode45(@(t,x) lotkacontrol(t,x,forcing(x,t),a,b,d,g),tspan,newX0,options);
        uNN = forcing(0,tspan);
        t = [t; tN; tNN];
        x = [x; xN; xNN];
        u = [u; uN'; uNN'];
        %% Implicit
        %    xT = diff(x(:,1));

        %    x(:,2) = [xT; xT(end,1)];
        %%
        
        
    case 'mixed'
        A = [4 5 4 3];
        Pf = 8; % Fundamental period
        K = 16;
        taulim = [0.1 3];
        states = [-1 1];
        Nswitch = 40;
        
        tspan1 = [0:dt:100];
        forcing = @(x,t) SI_Input(t,A,Pf,K,tspan1,taulim, Nswitch, states);
        [t,x] = ode45(@(t,x) lotkacontrol(t,x,forcing(x,t),a,b,d,g),tspan1,x0,options);
        
        u = zeros(size(tspan1));
        for i = 1:length(tspan1)
            u(i) = forcing(0,tspan1(i));
        end
        figure,plot(tspan1,u)
        
        
        A = 2;
        tspanv = [100:dt:200];
        forcingV = @(x,t) [(A*(sin(1*t)+sin(.1*t))).^2];
        [tv,xv]=ode45(@(t,x) lotkacontrol(t,x,forcingV(x,t),a,b,d,g),tspanv,x(end,:),options);
        uv = forcingV(0,tspanv);
        
        u = [u, uv(2:end)];
        x = [x; xv(2:end,:)];
        t = tspan';
end


%% Split into training and validation data set
xv = x(Ntrain+1:end,:);
x = x(1:Ntrain,:);

uv = u(Ntrain+1:end);
u = u(1:Ntrain);

tv = t(Ntrain+1:end);
t = t(1:Ntrain);

%tspanv = tspan(Ntrain+1:end);
%tspan = tspan(1:Ntrain);

%u = zeros(size(u,1),size(u,2)); % zeros as inputs

%figure,plot(tspan,u)

%%

% figure;
% plot(t,x,'LineWidth',1.5)
% xlabel('Time')
% ylabel('Population size')
% legend('Prey','Predator')
% set(gca,'LineWidth',1, 'FontSize',14)
% set(gcf,'Position',[100 100 300 200])
% set(gcf,'PaperPositionMode','auto')


% T = length(tspan);
% N = length(tspan);
% xmean = xref';

%% Time delay data
% if exist('Ndelay','var') == 1
%     X   = x - repmat(xmean,[T 1]);
%     Hx  = getHankelMatrix_MV(X,max(Ndelay));
%     if length(Ndelay) == 1 && Ndelay>1
%         Hx = Hx([1:2,2*Ndelay-1:2*Ndelay],:);
%     elseif length(Ndelay) == 1 && Ndelay==1
%         Hx = Hx(1:2,:);
%     end
%     Nt  = size(Hx,2);
%     
%     Hu = getHankelMatrix_MV(u',max(Ndelay));
%     if length(Ndelay) == 1 && Ndelay>1
%         Hu = Hu([1,Ndelay],:);
%     elseif length(Ndelay) == 1 && Ndelay==1
%         Hu = Hu;
%     end
% end