local a,b={},{}
local function c(d)
if b[d]==nil then b[d]=a[d]()or true end
return b[d]
end
a["Core/Game"]=function()
local d=game:GetService("Players")
local e=game:GetService("ReplicatedStorage")
local f={}
f.__index=f
local g=2
function f.new()
local self=setmetatable({},f)
self.Player=d.LocalPlayer
self.Requests={}
local i=e:WaitForChild("Modules")
local j,k,l=i.Data,i.Controllers,i.Packages
self.MobFolder=j.Mobs
self.Quests=self:Load(j.Quests)
self.Recipes=self:Load(j.Recipes)
self.Upgrades=self:Load(j.Upgrades)
self.Quality=self:Load(j.Quality)
self.Rarities=self:Load(j.Rarities)
self.Weapons=self:Load(j.Weapons)
self.Mobs=self:Load(j.Mobs)
self.Beacons=self:Load(j.Beacons)
self.SkillData=self:Load(j.Skills)
self.SkillTrees=self:Load(j.SkillTrees)
self.Onboarding=self:Load(j.Onboarding)
self.Water=self:Load(i.Services.WaterLevel)
self.Merchant=self:Load(j.Merchant)
self.Mounts=self:Load(j.Mounts)
self.ZoneGates=self:Load(j.ZoneGates)
self.Weapon=self:Load(k.WeaponController)
self.Skills=self:Load(k.Skills)
self.Forge=self:Load(k.Forge)
self.Stand=self:Load(k.Stand)
self.Menu=self:Load(k.Menu)
self.Settings=self:Load(k.Settings)
self.Cinematic=self:Load(k.Cinematic)
self.MountController=self:Load(k.MountController)
self.State=self:Load(l.StateService)
self.NetRay=self:Load(l.NetRay)
return self
end
function f:Call(i,...)
local j=setthreadidentity and getthreadidentity and getthreadidentity()
if j then
setthreadidentity(g)
end
local k=table.pack(pcall(i,...))
if j then
setthreadidentity(j)
end
if not k[1]then
error(k[2],0)
end
return table.unpack(k,2,k.n)
end
function f:Load(i)
return self:Call(require,i)
end
local h=12
local function i(j)
local k=nil
j:andThen(function(l)
k=typeof(l)=="table"and l or{ok=false,message="Unknown response"}
end):catch(function()
k={ok=false,message="Server did not respond"}
end)
local l=os.clock()+h
while not k and os.clock()<l do
task.wait()
end
return k or{ok=false,message="Server did not respond"}
end
function f:Request(k,l)
local m=self:Call(function()
local m=self.Requests[k]
if not m then
m=self.NetRay:RegisterRequestEvent(k,{timeout=10})
self.Requests[k]=m
end
return m:Request(l)
end)
return i(m)
end
function f:ForgeRequest(k)
return i(self:Call(self.Forge.Send,k))
end
function f:OnEffect(k)
return self:Call(function()
local l=self.NetRay:GetEvent("VFX")
local m=l.ClientManager.Events[l.Name]
l:OnEvent(k)
return function()
local n=m and m.Handlers and table.find(m.Handlers,k)
if n then
table.remove(m.Handlers,n)
end
end
end)
end
function f:MobData(k)
local l=self.MobFolder:FindFirstChild(k)
return l and self:Load(l)or nil
end
function f:DisplayName(k)
local _,_,n=self:Call(self.Rarities.FindItem,k)
return n and n.DisplayName or k
end
function f:HasState(k)
return self:Call(self.State.Has,k)==true
end
function f:Now()
return workspace:GetServerTimeNow()
end
function f:Character()
local k=self.Player.Character
local l=k and k:FindFirstChildOfClass("Humanoid")
local m=k and k:FindFirstChild("HumanoidRootPart")
if l and m and l.Health>0 then
return k,l,m
end
return nil
end
return f
end
a["Core/PlayerData"]=function()
local d={}
d.__index=d
function d.new(e)
return setmetatable({Game=e,Folder=e.Player:WaitForChild("Data")},d)
end
function d:Node(...)
local f=self.Folder
for _,h in{...}do
f=f and f:FindFirstChild(h)
end
return f
end
function d:Value(f,...)
local g=self:Node(...)
if g and g:IsA("ValueBase")then
return g.Value
end
return f
end
function d:Level()
return self:Value(1,"Progression","Level")
end
function d:Marks()
return self:Value(0,"Currencies","Marks")
end
function d:Crowns()
return self:Value(0,"Currencies","Crowns")
end
function d:Material(f)
return self:Value(0,"Inventory","Materials",f)
end
function d:ActiveQuests()
local f={}
local g=self:Node("Quests","Active")
for _,i in g and g:GetChildren()or{}do
if i:IsA("ValueBase")and self.Game.Quests.OnThisFloor(i.Name)then
f[i.Name]=i.Value
end
end
return f
end
local function e(f,g,h)
local i=f:FindFirstChild(g)
if i then
return i.Value
end
return h
end
function d:Weapons()
local g=self.Game
local h=self:Value("","Equipment","WeaponId")
local i={}
local j=self:Node("Inventory","Weapons")
for _,l in j and j:GetChildren()or{}do
local m=e(l,"ItemId",nil)
if m then
local n,o,p=g:Call(g.Rarities.FindItem,m)
if n=="Weapons"and p then
local q,r=e(l,"UpgradeLevel",0),e(l,"Merge",0)
local s=e(l,"Quality",g.Quality.Neutral)
local t=(p.Damage or 0)
*g.Quality.GetDamageMultiplier(s)
*g.Upgrades.Multiplier(q,r)
local u=1+(p.CriticalChance or 0)*((p.CriticalMultiplier or 2)-1)
table.insert(i,{
Id=l.Name,
ItemId=m,
Name=p.DisplayName or m,
Rarity=o,
Level=q,
Merge=r,
Quality=s,
Damage=t,
Dps=t*u/math.max(p.AttackSpeed or 0.5,0.1),
Class=p.Class,
LevelRequirement=p.LevelRequirement or 1,
NeedsArrows=typeof(p.Projectile)=="table"and not p.Projectile.Magic,
Admin=typeof(e(l,"GrantedById",nil))=="number",
Equipped=l.Name==h,
Protected=e(l,"Locked",false)
or e(l,"Favorited",false)
or e(l,"Starter",false),
})
end
end
end
table.sort(i,function(k,l)
if k.Damage==l.Damage then
return k.Id<l.Id
end
return k.Damage>l.Damage
end)
return i
end
function d:EquippedIds()
local g={
[self:Value("","Equipment","WeaponId")]=true,
[self:Value("","Equipment","Armor")]=true,
}
local h=self:Node("Equipment","Accessories")
for _,j in h and h:GetChildren()or{}do
if j:IsA("StringValue")then
g[j.Value]=true
end
end
g[""]=nil
return g
end
function d:IsEquipped(g)
return self:EquippedIds()[g]==true
end
function d:Gear(g)
local h,i={},self:EquippedIds()
local j=self:Node("Inventory",g)
for _,l in j and j:GetChildren()or{}do
local m=e(l,"ItemId",nil)
if m then
local n,o,p=self.Game:Call(self.Game.Rarities.FindItem,m)
if n==g and p then
table.insert(h,{
Id=l.Name,
ItemId=m,
Name=p.DisplayName or m,
Rarity=o,
Data=p,
LevelRequirement=p.LevelRequirement or 1,
Equipped=i[l.Name]==true,
})
end
end
end
return h
end
function d:BaseHealth()
return 100+5*(self:Level()-1)
end
function d:WeaponById(g)
for _,i in self:Weapons()do
if i.Id==g then
return i
end
end
return nil
end
function d:EquippedWeaponData()
return self.Game:Call(self.Game.Weapons.GetByName,self:Value("","Equipment","Weapon"))
end
function d:Dps()
for _,h in self:Weapons()do
if h.Equipped then
return math.max(h.Dps,0.5)
end
end
return 1
end
return d
end
a["Core/Config"]=function()
local d=game:GetService("HttpService")
local e={}
e.__index=e
local f="AscendiaOnline"
local g=f.."/config.json"
function e.new()
local self=setmetatable({Sections={},Saved={}},e)
local i,j=pcall(function()
return d:JSONDecode(readfile(g))
end)
if i and typeof(j)=="table"then
self.Saved=j
end
return self
end
function e:Section(i,j)
local k=j
for l,m in self.Saved[i]or{}do
if typeof(j[l])==typeof(m)then
k[l]=m
end
end
self.Sections[i]=k
return k
end
function e.Choice(h,i,j)
if not table.find(j,h[i])then
h[i]=j[1]
end
end
function e:Save()
local i,j=pcall(function()
if not isfolder(f)then
makefolder(f)
end
writefile(g,d:JSONEncode(self.Sections))
end)
if not i then
warn("[Ascendia] could not save config:",j)
end
end
return e
end
a["Core/Body"]=function()
local d={}
d.__index=d
function d.new()
return setmetatable({Urgent=nil,Holder=nil,Waiting={},Reserved=nil},d)
end
function d:HighestWaiting()
local f=nil
for g in self.Waiting do
if not f or g.Priority>f.Priority then
f=g
end
end
return f
end
function d:Reserve(f,g)
self.Reserved={Feature=f,Until=os.clock()+g}
end
function d:IsReserved(f)
local g=self.Reserved
return g~=nil and g.Feature.Enabled and os.clock()<g.Until
and g.Feature.Priority>f.Priority
end
function d:Acquire(f,g)
if self.Holder==f then
return true
end
self.Waiting[f]=true
while g()do
if not self.Holder and self:HighestWaiting()==f and not self:IsReserved(f)then
self.Waiting[f],self.Reserved=nil,nil
self.Holder=f
return true
end
task.wait(0.1)
end
self.Waiting[f]=nil
return false
end
function d:Release(f)
self.Waiting[f]=nil
if self.Holder==f then
self.Holder=nil
end
end
function d:ShouldYield(f)
local g=self:HighestWaiting()
return g~=nil and g.Priority>f.Priority
end
return d
end
a["Core/Keys"]=function()
local d={}
local e,f=pcall(function()
return game:GetService("VirtualInputManager")
end)
function d.Available()
return e and f~=nil
end
function d.Press(g,h,i)
if not d.Available()then
return
end
local j=g:GetAttribute(h)
d.Tap(Enum.KeyCode[typeof(j)=="string"and j~=""and j or i])
end
function d.Tap(g)
if not d.Available()then
return
end
task.spawn(function()
local h=pcall(f.SendKeyEvent,f,true,g,false,game)
task.wait(0.05)
e=pcall(f.SendKeyEvent,f,false,g,false,game)and h
end)
end
return d
end
a["Core/Walker"]=function()
local d=game:GetService("RunService")
local e=game:GetService("UserInputService")
local f=c("Core/Keys")
local g={}
g.__index=g
local h=Vector3.new(1,0,1)
local i=1
local j=1.5
local k=4
local l=0.12
local m=6
local n=0.2
local o=1.5
local p=1
local q=0.7
local r=0.1
local s=0.2
local t=0.7
local u=0.16
local v=0.5
local w=24
local x="AscendiaWalk"
function g.new(y)
local self=setmetatable({Game=y,Active=false,Settled=false,PressedAt=0,DashAt=0,Dashes=0},g)
self.Urgent=nil
self.Avoid=nil
self.Focus=nil
self.Bind=x..os.clock()
local A=pcall(d.BindToRenderStep,d,self.Bind,Enum.RenderPriority.Input.Value+1,function()
self:Drive()
end)
self.Bound=A
return self
end
function g:Press(z,A)
f.Press(self.Game.Player,z,A)
end
function g:SetSprint(z,A)
if(z:GetAttribute("Sprinting")==true)==A or os.clock()-self.PressedAt<o or e:GetFocusedTextBox()then
return
end
self.PressedAt=os.clock()
self:Press("SprintKey","LeftShift")
end
function g:Dash(z,A,B,C,D,E)
local F=self.Urgent and self.Urgent(B)
local G=F~=nil and D/A.WalkSpeed>F-r
if not f.Available()or os.clock()-self.DashAt<t or z:GetAttribute("DodgeCooldown")==true or e:GetFocusedTextBox()
or E<(G and u or v)or not G and D<w then
return
end
self.DashAt=os.clock()
self.Dashes+=1
B.CFrame=CFrame.lookAlong(B.Position,C)
self:Press("DodgeKey","F")
end
function g:Drive()
local _,A=self.Game:Character()
if self.Direction and A then
A:Move(self.Direction)
end
end
function g:Face(z,A)
local B=self.Focus and os.clock()-self.DashAt>s and self.Focus(A)
local C=B and(B-A.Position)*h
local D=C~=nil and C~=false and C.Magnitude>0.5
if D then
A.CFrame=CFrame.lookAlong(A.Position,C)
end
if D or self.Turned then
self.Turned=D
z.AutoRotate=not D
end
end
function g:Halt(z)
self.Direction=nil
z:Move(Vector3.zero)
end
function g:Ride(z)
self.Active,self.Settled,self.CheckAt=true,false,nil
self.Direction=z
end
function g:Wait(z)
self.Active,self.Settled,self.CheckAt=true,false,nil
self:Halt(z)
end
function g:Step(z,A)
local B,C,D=self.Game:Character()
if not B then
return
end
local E=os.clock()
local F=((z.Position-D.Position)*h).Magnitude
self.Active,self.StoppedAt=true,nil
local G=self.Settled and F<=k and((z.Position-self.SettledGoal)*h).Magnitude<=j
if G or F<=i then
if not G then
self.SettledGoal=z.Position
end
if not self.Settled then
self.Settled,self.SettledAt=true,E
self:Halt(C)
end
D.CFrame=z.Rotation+D.Position
if E-self.SettledAt>p then
self:SetSprint(B,false)
end
return
end
if self.Settled or not self.CheckAt then
self.Settled=false
self.CheckAt,self.CheckFrom=E,D.Position
elseif E-self.CheckAt>q then
C.Jump=((D.Position-self.CheckFrom)*h).Magnitude<1.5
self.CheckAt,self.CheckFrom=E,D.Position
end
local H=((A and A.Point or z.Position)-D.Position)*h
local I=H.Magnitude>0.05 and H.Unit or Vector3.zero
F=A and math.max(A.Remaining,F)or F
if A and not A.Jump and self.Avoid then
I=self.Avoid(D.Position,I,z.Position,C.WalkSpeed)
end
if A and A.Jump then
C.Jump=true
end
self.Direction=I*math.clamp(F/(C.WalkSpeed*l),0.3,1)
local J=(B:GetAttribute("Stamina")or 0)/(B:GetAttribute("MaxStamina")or 100)
if F>m and J>n then
self:SetSprint(B,true)
end
self:Face(C,D)
if not A then
self:Dash(B,C,D,I,F,J)
end
end
function g:Stop()
if not self.Active then
self:CoolDown()
return
end
self.Active,self.Settled,self.CheckAt=false,false,nil
self.StoppedAt=os.clock()
self.Direction=nil
local z,A=self.Game:Character()
if z then
if self.Turned then
self.Turned=false
A.AutoRotate=true
end
self:Halt(A)
end
end
function g:Release()
if self.Active then
self:Stop()
end
self.StoppedAt=nil
end
function g:CoolDown()
if not self.StoppedAt or os.clock()-self.StoppedAt<p then
return
end
local z=self.Game:Character()
if z and z:GetAttribute("Sprinting")==true and z:GetAttribute("Mounted")~=true then
self:SetSprint(z,false)
else
self.StoppedAt=nil
end
end
function g:Destroy()
self:Stop()
local z=self.Game:Character()
if self.StoppedAt and z then
self.PressedAt=0
self:SetSprint(z,false)
end
if self.Bound then
d:UnbindFromRenderStep(self.Bind)
end
end
return g
end
a["Core/Regions"]=function()
local d={}
d.__index=d
local e=Vector3.new(1,0,1)
local f=170
local g=23
local h=2
local i={
Death={Cost=60,Keep=600},
Blocked={Cost=20,Keep=300},
}
local j,k=4,24
local l=450
local m=2500
local n=0.002
local o=40
local p=12
local q=180
local r=2
local function s(t)
return math.round(t.X/f),math.round(t.Z/f)
end
local function t(u,v)
return("%d,%d"):format(u,v)
end
local function u(v)
return Vector3.new(v.X*f,0,v.Z*f)
end
function d.new()
return setmetatable({
Dangers=nil,
Marks={},Costs={},Signature="",Cache={},Cached=0,CheckAt=0,Searches=0,
},d)
end
function d:Mark(w,x)
local y,z=s(w)
self.Marks[t(y,z)..x]={Key=t(y,z),Kind=x,Until=os.clock()+i[x].Keep}
self.CheckAt=0
if x=="Death"then
self.Trip=nil
end
end
function d:Refresh()
local w=os.clock()
if w<self.CheckAt then
return
end
self.CheckAt=w+h
local x={}
for _,z in self.Dangers and self.Dangers()or{}do
local A=t(s(z))
x[A]=math.min((x[A]or 0)+j,k)
end
for y,z in self.Marks do
if z.Until<w then
self.Marks[y]=nil
else
x[z.Key]=(x[z.Key]or 0)+i[z.Kind].Cost
end
end
local y={}
for z,A in x do
table.insert(y,z.."="..A)
end
table.sort(y)
local z=table.concat(y,";")
if z~=self.Signature then
self.Signature,self.Costs,self.Cache,self.Cached=z,x,{},0
end
end
local function v(w,x)
table.insert(w,x)
local y=#w
while y>1 do
local z=y//2
if w[z].F<=w[y].F then
break
end
w[z],w[y]=w[y],w[z]
y=z
end
end
local function w(x)
local y,z=x[1],table.remove(x)
if#x>0 then
x[1]=z
local A=1
while true do
local B=A*2
if B>#x then
break
elseif B<#x and x[B+1].F<x[B].F then
B+=1
end
if x[A].F<=x[B].F then
break
end
x[A],x[B]=x[B],x[A]
A=B
end
end
return y
end
function d:Search(y,z,A,B)
self.Searches+=1
local C=self.Costs
local function D(E,F)
return math.sqrt((A-E)^2+(B-F)^2)*f/g
end
local E={X=y,Z=z,G=0,F=D(y,z)}
local F,G,H={[t(y,z)]=E},{E},0
local I,J=t(A,B),os.clock()+n
while#G>0 and H<m do
local K=w(G)
if not K.Done then
K.Done=true
H+=1
if K.X==A and K.Z==B then
local L={}
while K do
table.insert(L,1,K)
K=K.Parent
end
return L
end
for L= -1,1 do
for M= -1,1 do
if L~=0 or M~=0 then
local N,O=K.X+L,K.Z+M
local P=t(N,O)
local Q=K.G+math.sqrt(L*L+M*M)*f/g+(P~=I and C[P]or 0)
local R=F[P]
if not R or Q<R.G then
local S={X=N,Z=O,G=Q,F=Q+D(N,O),Parent=K}
F[P]=S
v(G,S)
end
end
end
end
if H%32==0 and os.clock()>J then
task.wait()
J=os.clock()+n
end
end
end
return nil
end
function d:Route(y,z)
local A,B=s(y)
local C,D=s(z)
local E=t(A,B)..">"..t(C,D)
local F=self.Cache
if F[E]==nil then
if self.Cached>=o then
F,self.Cached={},0
self.Cache=F
end
F[E]=self:Search(A,B,C,D)or false
self.Cached+=1
end
return F[E]or nil
end
function d:Crosses(y,z,A)
local B=(z-y)*e
local C,D=t(s(y)),t(s(A))
local E=math.max(math.ceil(B.Magnitude/(f/4)),1)
for F=0,E do
local G=t(s(y+B*(F/E)))
if G~=C and G~=D and self.Costs[G]then
return true
end
end
return false
end
function d:Straight(y,z)
local A=(z-y)*e
local B=A.Magnitude/g
local C={[t(s(y))]=true,[t(s(z))]=true}
local D=math.max(math.ceil(A.Magnitude/(f/4)),1)
for E=0,D do
local F=t(s(y+A*(E/D)))
if not C[F]then
C[F]=true
B+=self.Costs[F]or 0
end
end
return B
end
function d:Decide(y,z,A)
local B={Goal=A,Index=1,Repeats=0,Until=os.clock()+q}
self.Trip=B
if next(self.Costs)~=nil and self:Crosses(y,z,z)then
local C=self:Route(y,z)
if C and self:Straight(y,z)-C[#C].G>=p then
B.Route=C
end
end
return B
end
function d:Next(y,z)
self:Refresh()
local A,B=t(s(z)),self.Trip
if not B or B.Goal~=A or os.clock()>B.Until then
B=self:Decide(y,z,A)
end
local C=B.Route
if not C then
return nil
end
local D,E=B.Index,math.huge
for F=B.Index,#C do
local G=((u(C[F])-y)*e).Magnitude
if G<E then
D,E=F,G
end
end
B.Repeats=D>B.Index and 0 or B.Repeats+1
B.Index=D
if E>f*2 or B.Repeats>r then
B.Route=nil
return nil
end
local F=nil
for G=D+1,#C-1 do
local H=u(C[G])
if((H-y)*e).Magnitude>l or F and self:Crosses(y,H,z)then
break
end
F=H
end
return F and Vector3.new(F.X,y.Y,F.Z)
end
function d:GiveUp()
if self.Trip then
self.Trip.Route=nil
end
end
return d
end
a["Core/Roads"]=function()
local d={}
d.__index=d
local e=Vector3.new(1,0,1)
local f=60
local g=15
local h=30
local i=450
local j=150
d.List={
[3]={
{
Narrow={-2700,-2040},
Points={
Vector3.new(-10334,-287,-1330),Vector3.new(-10334,-285,-1390),Vector3.new(-10326,-284,-1420),Vector3.new(-10312,-282,-1480),
Vector3.new(-10310,-280,-1540),Vector3.new(-10304,-277,-1600),Vector3.new(-10298,-270,-1660),Vector3.new(-10297,-261,-1720),
Vector3.new(-10295,-251,-1780),Vector3.new(-10294,-240,-1840),Vector3.new(-10294,-226,-1900),Vector3.new(-10293,-211,-1960),
Vector3.new(-10292,-198,-2020),Vector3.new(-10294,-195,-2050),Vector3.new(-10295,-197,-2080),Vector3.new(-10293,-199,-2110),
Vector3.new(-10293,-203,-2140),Vector3.new(-10292,-208,-2170),Vector3.new(-10290,-215,-2200),Vector3.new(-10288,-229,-2230),
Vector3.new(-10288,-244,-2260),Vector3.new(-10284,-258,-2290),Vector3.new(-10279,-264,-2320),Vector3.new(-10279,-256,-2350),
Vector3.new(-10279,-262,-2380),Vector3.new(-10279,-276,-2410),Vector3.new(-10280,-291,-2440),Vector3.new(-10278,-304,-2470),
Vector3.new(-10279,-307,-2500),Vector3.new(-10279,-307,-2560),Vector3.new(-10279,-307,-2620),Vector3.new(-10279,-308,-2670),
Vector3.new(-10292,-308,-2700),Vector3.new(-10292,-299,-2735),Vector3.new(-10292,-299,-2785),Vector3.new(-10292,-308,-2830),
},
},
},
}
function d.new()
return setmetatable({Roads=d.List[workspace:GetAttribute("Floor")or 1]or{}},d)
end
local function k(l,m)
return((l-m)*e).Magnitude
end
local function l(m,n)
local o,p=1,math.huge
for q,r in m do
local s=k(r,n)
if s<p then
o,p=q,s
end
end
return o,p
end
local function m(n,o)
local p,q=n[1],math.huge
for r=2,#n do
local s,t=n[r-1],n[r]-n[r-1]
local u=math.clamp(((o-s)*e):Dot(t*e)/(t*e):Dot(t*e),0,1)
local v=s+t*u
if k(v,o)<q then
p,q=v,k(v,o)
end
end
return p,q
end
function d:Route(o,p)
for _,r in self.Roads do
local s=r.Points
local t,u=m(s,o)
local v,w=l(s,o),l(s,p)
if v~=w then
local x=w>v and 1 or-1
if u<=j and t.Y-o.Y>g then
return nil,t
elseif u<=f and math.abs(o.Y-t.Y)<=g then
if((o-s[v])*e):Dot(s[v+x]-s[v])>0 then
v+=x
end
elseif u>i or v~=(x==1 and 1 or#s)then
continue
end
local y={}
for z=v,w,x do
table.insert(y,s[z])
end
return y
end
end
return nil
end
function d:Narrow(o,p)
p=p or 0
for _,r in self.Roads do
if o.Z>=r.Narrow[1]-p and o.Z<=r.Narrow[2]+p then
local s,t=m(r.Points,o)
if t<=h+p and math.abs(o.Y-s.Y)<=g+p then
return r
end
end
end
return nil
end
function d:Keep(o,p)
local q=self:Narrow(o)
if not q then
return p
end
local r=m(q.Points,p)
return Vector3.new(r.X,r.Y+3,r.Z)
end
return d
end
a["Core/Navigator"]=function()
local d=game:GetService("PathfindingService")
local e=c("Core/Regions")
local f=c("Core/Roads")
local g={}
g.__index=g
local h=Vector3.new(1,0,1)
local i={Water=12}
local j={AgentRadius=2,AgentHeight=5,AgentCanJump=true,WaypointSpacing=8,Costs=i}
local k={AgentRadius=4,AgentHeight=9,AgentCanJump=true,WaypointSpacing=12,Costs=i}
local l=450
local m=700
local n=170
local o=5
local p=60
local q,r=8,3
local s=20
local t=12
local u=3
local v=40
local w=420
local x={450,250,120}
local y={0,30,-30,60,-60,100,-100}
local z=12
local A=140
local B=10
local C=40
local D=8
local E=40
local F=7
local G=50
local H=400
local I=12
local J=36
local K=60
local L=25
local M=6
local N=1
local O=3
local P=0.45
local Q,R=350,20
local S={95,190,285}
local T=30
local U=16
local V,W=180,45
local X=250
local Y=2.5
local function Z(aa,ab)
return((aa-ab)*h).Magnitude
end
local function aa(ab,ac,ad)
local ae=(ad-ac)*h
local af=ae.Magnitude
if af<0.1 then
return Z(ab,ad)
end
local ag=math.clamp(((ab-ac)*h):Dot(ae)/(af*af),0,1)
return Z(ab,ac+ae*ag)
end
function g.new(ab)
local self=setmetatable({Mover=ab,Version=0,Plans=0,Passages={},Links={},Active=0,EscapeAt=0,Escapes=0,Repaths=0,Watching={}},g)
self.Regions=e.new()
self.Roads=f.new()
self:Reset()
return self
end
function g:Reset()
self.Version+=1
self:Unwatch()
self.Goal,self.Path,self.Computing,self.Blocked=nil,nil,false,false
self.NextPlan,self.Failures,self.Stuck,self.CurvedUntil=0,0,0,0
self.CheckAt,self.SightAt,self.Sight=nil,0,false
self.Visited,self.Closest,self.Legs={},math.huge,0
self.Bend,self.AimPath,self.HopTo=0,nil,nil
end
function g:Compute(ac,ad,ae)
while self.Active>=U do
task.wait()
end
self.Active+=1
local af=d:CreatePath(ae)
local ag=pcall(af.ComputeAsync,af,ac,ad)
self.Active-=1
if not ag or af.Status~=Enum.PathStatus.Success then
return nil
end
local ah,ai={Points={},Jumps={},Length=0},ac
for aj,ak in af:GetWaypoints()do
ah.Points[aj]=ak.Position
ah.Jumps[aj]=ak.Action==Enum.PathWaypointAction.Jump
ah.Length+=(ak.Position-ai).Magnitude
ai=ak.Position
end
ah.Sources={{Path=af,Points=ah.Points}}
return#ah.Points>0 and ah or nil
end
function g:Link(ac,ad)
local ae=("%d,%d,%d>%d,%d,%d"):format(ac.X,ac.Y,ac.Z,ad.X,ad.Y,ad.Z)
local af=self.Links[ae]
if af and os.clock()<af.Until then
return af.Path
end
local ag=self:Compute(ac,ad,j)
self.Links[ae]={Path=ag,Until=os.clock()+(ag and V or W)}
return ag
end
function g:PruneLinks()
local ac=os.clock()
for ad,ae in self.Links do
if ae.Until<ac then
self.Links[ad]=nil
end
end
end
function g:Unwatch()
for _,ad in self.Watching do
ad:Disconnect()
end
table.clear(self.Watching)
end
function g:Watch(ac)
for _,ae in ac.Sources or{}do
local af=ae.Path.Blocked
if af then
table.insert(self.Watching,af:Connect(function(ag)
self:OnBlocked(ae.Points[ag])
end))
end
end
end
function g:Obstructed(ac,ad)
self.Mover:UpdateGround()
for _,af in{1.5,4}do
local ag=Vector3.new(0,af,0)
local ah=workspace:Raycast(ac+ag,ad-ac,self.Mover.Ray)
if ah and ah.Instance~=workspace.Terrain then
return true
end
end
return self.Mover:GroundY(ad+Vector3.new(0,u,0))==nil
end
function g:OnBlocked(ac)
local ad=self.Path
if not ad or not ac then
return
end
for ae=ad.Index,#ad.Points do
if ad.Points[ae]==ac then
if not self:Obstructed(ad.Points[ae-1]or ac,ac)then
return
end
self.Repaths+=1
table.clear(self.Links)
self.Regions:Mark(ac,"Blocked")
self.Path=nil
self.CurvedUntil=os.clock()+3
return
end
end
end
function g:Ground(ac)
for _,ae in{60,200}do
local af=self.Mover:GroundY(ac,ae)
if af then
return Vector3.new(ac.X,af-3,ac.Z)
end
end
for _,ae in S do
local af=self.Mover:GroundY(ac-Vector3.new(0,ae,0),50)
if af then
return Vector3.new(ac.X,af-3,ac.Z)
end
end
return nil
end
function g:Search(ac,ad,ae)
local af,ag=self.Version,os.clock()+(ae and r or q)
local ah={Position=ac,Cost=0,Guess=Z(ad,ac)}
local ai,aj,ak,al={},{ah},nil,0
self:PruneLinks()
local function am(an,ao,ap)
local aq=self:Link(an.Position,ao)
local ar=aq and an.Cost+aq.Length
if not aq then
return
elseif not ap then
if not ak or ar<ak.Cost then
ak={Parent=an,Path=aq,Cost=ar}
end
elseif not ai[ap]or ar<ai[ap].Cost then
ai[ap]={Position=ao,Cost=ar,Guess=ar+Z(ad,ao),Parent=an,Path=aq}
table.insert(aj,ai[ap])
end
end
while not(ae and ak)and#aj>0 and al<p and os.clock()<ag and self.Version==af do
table.sort(aj,function(an,ao)
return an.Guess>ao.Guess
end)
if ak and aj[#aj].Guess>=ak.Cost then
break
end
local an=0
local function ao(...)
an+=1
task.spawn(function(...)
pcall(am,...)
an-=1
end,...)
end
for _=1,math.min(o,#aj)do
local aq=table.remove(aj)
al+=1
if ae and Z(ad,aq.Position)<=ah.Guess-ae then
ak=ak and ak.Cost<=aq.Cost and ak or aq
break
end
if Z(ad,aq.Position)<=l then
ao(aq,ad)
end
local ar,as=math.round(aq.Position.X/n),math.round(aq.Position.Z/n)
for at= -1,1 do
for au= -1,1 do
local av=(ar+at)..","..(as+au)
local aw=Vector3.new((ar+at)*n,aq.Position.Y,(as+au)*n)
local ax=ai[av]
if Z(aw,aq.Position)>20 and Z(aw,ac)<m*1.2
and not(ax and ax.Cost<=aq.Cost+Z(aw,aq.Position))then
local ay=ax and ax.Position or self:Ground(aw)
if ay then
ao(aq,ay,av)
end
end
end
end
end
while an>0 and os.clock()<ag do
task.wait()
end
end
if not ak then
if ae or self.Version~=af then
return nil
end
local an,ao=self:Edge(ad,ac),math.huge
for _,aq in g.Values(ai,ah)do
local ar=Z(aq.Position,an)+aq.Cost*0.1
if ar<ao then
ak,ao=aq,ar
end
end
table.insert(self.Passages,{From=ak.Position,To=an})
return g.Join(ak,ac,an)
end
return g.Join(ak,ac)
end
function g.Values(ab,ac)
local ad={ac}
for _,af in ab do
table.insert(ad,af)
end
return ad
end
function g:Level(ac)
for ad=0,7 do
local ae=ad*math.pi/4
local af=self.Mover:GroundY(ac+Vector3.new(math.cos(ae)*t,u,math.sin(ae)*t),6)
if not af or math.abs(af-u-ac.Y)>5 then
return false
end
end
return true
end
function g:Edge(ac,ad)
local ae,af,ag=((ad-ac)*h).Unit,ac,ac.Y
for ah=s,math.min(Z(ac,ad),w),s do
local ai=ac+ae*ah
local aj=self.Mover:GroundY(Vector3.new(ai.X,ag,ai.Z),12)
local ak=aj and Vector3.new(ai.X,aj-3,ai.Z)
if not ak or not self:Compute(ak,ac,j)then
break
end
ag=ak.Y
if self:Level(ak)then
af=ak
end
end
return af
end
function g:KnownPassage(ac,ad)
for ae=#self.Passages,1,-1 do
local af=self.Passages[ae]
if af.UsedAt and os.clock()-af.UsedAt<v then
table.remove(self.Passages,ae)
elseif Z(af.To,ad)<=l and Z(af.From,ac)<=l and self:Compute(af.To,ad,j)then
local ag=Z(af.From,ac)<5 and{Points={ac},Jumps={false},Length=0}
or self:Compute(ac,af.From,j)
if ag then
ag.HopTo=af.To
return ag
end
end
end
return nil
end
function g.Join(ab,ac,ad)
local ae,af={},ab
while af.Path do
table.insert(ae,1,af.Path)
af=af.Parent
end
local ag={Points={ac},Jumps={false},Length=ab.Cost,HopTo=ad,Sources={}}
for _,ai in ae do
table.move(ai.Points,1,#ai.Points,#ag.Points+1,ag.Points)
table.move(ai.Jumps,1,#ai.Jumps,#ag.Jumps+1,ag.Jumps)
table.move(ai.Sources,1,#ai.Sources,#ag.Sources+1,ag.Sources)
end
return ag
end
function g:FollowRoad(ac,ad)
local ae,af=self.Roads:Route(ac,ad)
if af then
return{Points={ac},Jumps={false},Length=0,Sources={},Complete=true,HopTo=af}
elseif not ae then
return nil
end
local ag=Z(ae[1],ac)>z
local ah=ag and self:Compute(ac,ae[1],j)
if ag and not ah and Z(ae[1],ac)>z*4 then
return nil
end
ah=ah or{Points={ac},Jumps={false},Length=0,Sources={}}
for _,aj in ae do
ah.Length+=(aj-ah.Points[#ah.Points]).Magnitude
table.insert(ah.Points,aj)
table.insert(ah.Jumps,false)
end
return ah
end
function g:Plan(ac,ad,ae)
local af=Z(ad,ac)
local ag=ae and k or j
local ah=self:FollowRoad(ac,ad)
if ah then
return ah
end
local ai=af>X and self.Regions:Next(ac,ad)
local aj=ai and self:Ground(ai)
local ak=aj and self:Compute(ac,aj,ag)
if ak and ak.Length<=Z(aj,ac)*Y then
return ak
elseif ai then
self.Regions:GiveUp()
end
if af<=m then
local al=self.Mover:GroundY(ad,1)
local am=al and Vector3.new(ad.X,al-3,ad.Z)or ad
local an=self:Compute(ac,am,ag)or ae and self:Compute(ac,am,j)
ag=j
for ao=0,af<=l and 5 or 0 do
if an then
an.Complete=true
return an
end
local ap=ao*math.pi/3
local aq=self:Ground(am+Vector3.new(math.cos(ap),0,math.sin(ap))*F)
an=aq and self:Compute(ac,aq,ag)
end
an=an or self:KnownPassage(ac,am)or self:Search(ac,am)
if an then
an.Complete=true
return an
end
end
local al=((ad-ac)*h).Unit
local function am()
if af<=l or os.clock()<self.EscapeAt then
return nil
end
local an=self:Search(ac,ad,Q)
self.EscapeAt=an and 0 or os.clock()+R
self.Escapes+=an and 1 or 0
return an
end
for _,ao in x do
local ap=ao==x[2]and am()
if ap then
return ap
end
local aq,ar=nil,math.huge
for _,at in y do
if ao<af or at~=0 then
local au=math.rad(at)
local av,aw=math.cos(au),math.sin(au)
local ax=Vector3.new(al.X*av+al.Z*aw,0,al.Z*av-al.X*aw)
local ay=self:Ground(ac+ax*ao)
local az=ay and self:Compute(ac,ay,ag)
if az then
local aA=az.Length+Z(ad,ay)*1.3
for _,aC in self.Visited do
if Z(aC,ay)<G then
aA+=H
end
end
if at==0 and aA<af*1.4 then
return az
elseif aA<ar then
aq,ar=az,aA
end
end
end
end
if aq then
local as=af-Z(ad,aq.Points[#aq.Points])
return as<aq.Length*P and am()or aq
end
end
return nil
end
function g:Request(ac,ad,ae,af)
if self.Computing or os.clock()<self.NextPlan then
return
end
self.Computing=true
self.Plans+=1
local ag,ah=self.Version,self.Path
task.spawn(function()
local ai,aj=pcall(self.Plan,self,ac,ad,ae)
if self.Version~=ag then
return
end
self.Computing=false
self.NextPlan=os.clock()+0.5
if not ai or not aj then
self.Failures+=1
self.Blocked=self.Blocked or not af and self.Failures>=2
return
end
self.Failures=0
local ak=aj.Points[#aj.Points]
if not aj.Complete then
local al=Z(ad,ak)
table.insert(self.Visited,ak)
self.Legs=al<self.Closest-20 and 0 or self.Legs+1
self.Closest=math.min(self.Closest,al)
self.Blocked=self.Blocked or self.Legs>I
end
if af and self.Path==ah then
for al,am in aj.Points do
table.insert(ah.Points,am)
table.insert(ah.Jumps,aj.Jumps[al])
end
ah.Complete,ah.Goal,ah.HopTo=aj.Complete,ad,aj.HopTo
self:Watch(aj)
elseif not af then
aj.Goal,aj.Index=ad,1
self:Unwatch()
self.Path=aj
self:Watch(aj)
end
end)
end
function g:Clear(ac,ad)
if os.clock()<self.SightAt then
return self.Sight
end
self.SightAt=os.clock()+0.2
self.Sight=false
local ae=ad-ac
if math.abs(ae.Y)>5 then
return false
end
self.Mover:UpdateGround()
for _,ag in{0,-1.5}do
if workspace:Raycast(ac+Vector3.new(0,ag,0),ae,self.Mover.Ray)then
return false
end
end
for _,ag in{0.33,0.66}do
local ah=self.Mover:GroundY(ac+ae*ag,3)
if not ah or math.abs(ah-(ac.Y+ae.Y*ag))>5 then
return false
end
end
self.Sight=true
return true
end
function g:CheckStuck(ac)
local ad=os.clock()
if not self.CheckAt then
self.CheckAt,self.CheckFrom=ad,ac
elseif ad-self.CheckAt>=N then
if(ac-self.CheckFrom).Magnitude<O then
self.Stuck+=1
if self.Stuck%2==0 then
self.Path,self.CurvedUntil=nil,ad+6
if self.Goal and Z(self.Goal,ac)>T then
self.Regions:Mark(ac,"Blocked")
end
end
self.Blocked=self.Blocked or self.Stuck>=6
else
self.Stuck=0
end
self.CheckAt,self.CheckFrom=ad,ac
end
return self.Stuck>0
end
function g.CatchUp(ab,ac)
local ad,ae=nil,L
for af=ab.Index,math.min(ab.Index+6,#ab.Points)do
local ag=Z(ab.Points[af],ac)
if ag<ae then
ad,ae=af,ag
end
end
ab.Index=ad or ab.Index
end
function g:LookAhead(ac,ad)
local ae=os.clock()
if self.AimPath==ac and ae<self.AimAt and self.Aim>=ac.Index then
return math.min(self.Aim,#ac.Points)
end
self.Mover:UpdateGround()
local af=ac.Index
for ag=ac.Index+1,#ac.Points do
local ah=ac.Points[ag]+Vector3.new(0,4,0)-ad
if(ah*h).Magnitude>J or workspace:Raycast(ad,ah,self.Mover.Ray)then
break
end
af=ag
end
self.AimPath,self.Aim,self.AimAt=ac,af,ae+0.1
return af
end
function g.BendAhead(ab,ac)
local ad,ae,af,ag=ab.Points,nil,0,0
local ah=ac
for ai=ab.Index,#ad do
local aj=(ad[ai]-ah)*h
if aj.Magnitude>4 then
ae=ae or aj.Unit
ag=math.max(ag,math.deg(math.acos(math.clamp(ae:Dot(aj.Unit),-1,1))))
af+=aj.Magnitude
ah=ad[ai]
if af>K then
break
end
end
end
return ag
end
function g:Steer(ac,ad,ae)
local af=Z(ad,ac)
if self.Goal and Z(ad,self.Goal)>math.max(D,af*0.15)then
self.Closest,self.Legs=math.huge,0
table.clear(self.Visited)
self.Goal=nil
end
self.Goal=self.Goal or ad
if os.clock()>self.CurvedUntil and(af<=B or af<=C and self:Clear(ac,ad))then
self.Path,self.Bend=nil,0
return ad,self:CheckStuck(ac),af
end
local ag=self.Path
if not ag or ag.Goal~=self.Goal then
self:Request(ac,self.Goal,ae)
end
if not ag then
self.CheckAt=nil
return nil,false,af
end
local ah,ai=ag.Points,ae and 10 or 4
if ae then
g.CatchUp(ag,ac)
end
while ag.Index<#ah do
local aj,ak=ah[ag.Index],ah[ag.Index-1]
local al=Z(aj,ac)
local am=ak and al<12 and((ac-aj)*h):Dot((aj-ak)*h)>0
if al>ai and not am then
break
end
ag.Index+=1
end
local aj=ah[#ah]
local ak=Z(ah[ag.Index],ac)
if aa(ac,ah[ag.Index-1]or ah[ag.Index],ah[ag.Index])>E then
self.Path=nil
return nil,false,af
end
for al=ag.Index+1,#ah do
ak+=Z(ah[al],ah[al-1])
end
if not ag.Complete then
if ak<A and ag.Goal==self.Goal then
self:Request(aj,self.Goal,ae,true)
end
if ak<=ai then
self.Path=nil
end
ak+=Z(ad,aj)
elseif ag.HopTo and ak<=math.max(ai,M)then
self.HopTo,self.Blocked=ag.HopTo,true
for _,am in self.Passages do
if am.To==ag.HopTo then
am.UsedAt=os.clock()
end
end
return ad,false,af
elseif ak<=ai then
return ad,self:CheckStuck(ac),af
end
local al=ag.Index
if ae then
al=self:LookAhead(ag,ac)
self.Bend=g.BendAhead(ag,ac)
end
local am=ag.Jumps[ag.Index]and Z(ah[ag.Index],ac)<6
return ah[al],self:CheckStuck(ac)or am,ak
end
return g
end
a["Core/Rider"]=function()
local d=game:GetService("RunService")
local e={}
e.__index=e
local f=120
local g="MountConjuration"
local h=Vector3.new(1,0,1)
local i=30
local j=45
local k=16
local l=5
local m,n=15,300
local o=8
local p=45
local q,r=2.5,8
local s,t=30,45
local u=0.4
local v,w=14,1.6
local x=26
local y="AscendiaFlight"
function e.new(z,A,B)
local self=setmetatable({
Game=z,Mover=A,Settings=B,
Forbidden=nil,
RetryAt=0,ToggledAt= -math.huge,Failures=0,Rides=0,
},e)
self.Bind=y..os.clock()
self.Bound=pcall(d.BindToRenderStep,d,self.Bind,Enum.RenderPriority.Camera.Value+2,function()
self:HoldCamera()
end)
return self
end
function e:Riding()
local A=self.Game:Character()
return A~=nil and A:GetAttribute("Mounted")==true
end
function e:Busy()
return self.CalledAt~=nil or self:Riding()
end
function e:Definition()
local A=workspace:FindFirstChild("Mounts")
for _,C in A and A:GetChildren()or{}do
if C:GetAttribute("OwnerUserId")==self.Game.Player.UserId then
return self.Game.Mounts.Get(C:GetAttribute("MountKind")or"")
end
end
return nil
end
function e:Flying()
if not self:Riding()or self.Game.Player:GetAttribute("NoFlight")then
return false
end
local A=self:Definition()
return A~=nil and A.Flight~=nil and A.Flight.Only==true
end
function e:Available()
return self.Settings.UseMount and self.Rides>0 and self.Failures==0
end
function e:Toggle()
self.ToggledAt=os.clock()
task.spawn(function()
pcall(self.Game.Call,self.Game,self.Game.Skills.Cast,g)
end)
end
function e:CanCall(A,B,C)
local D=self.Game.Player
return self.Settings.UseMount
and not(self.Forbidden and self.Forbidden())
and not self.Mover.Navigator.Roads:Narrow(B.Parent.HumanoidRootPart.Position,f)
and C>=self.Settings.MountFrom
and os.clock()>=self.RetryAt
and A:GetAttribute("MountBusy")~=true
and B.FloorMaterial~=Enum.Material.Air
and(D:GetAttribute("CombatUntil")or 0)<=self.Game:Now()
and D:GetAttribute("InDungeon")==nil
and D:GetAttribute("InSanctuary")==nil
and self.Game:Call(self.Game.Skills.Has,g)==true
and self.Game:Call(self.Game.Skills.GetCooldown,g)<=0
end
function e:Dismount()
local A=os.clock()
self.Pitch=nil
self.LeaveSince=self.LeaveSince or A
self.RetryAt=math.max(self.RetryAt,A+5)
if A-self.ToggledAt>1 then
self:Toggle()
end
return A-self.LeaveSince<5
end
function e:Update(A,B,C,D,E,F)
local G=os.clock()
if A:GetAttribute("Mounted")~=true then
if self.RiddenAt then
self.RiddenAt,self.LeaveSince,self.Pitch=nil,nil,nil
self.RetryAt=math.max(self.RetryAt,G+5)
elseif self.CalledAt and G-self.CalledAt>l then
self.CalledAt=nil
self.Failures+=1
self.RetryAt=G+(self.Failures>=2 and n or m)
elseif not self.CalledAt and self:CanCall(A,B,E)then
self.CalledAt=G
self:Toggle()
end
return nil
end
if not self.RiddenAt then
self.RiddenAt,self.CalledAt,self.Failures=G,nil,0
self.Rides+=1
self.CheckFrom,self.CheckAt,self.GallopAt=C.Position,G,0
self.HeldFrom,self.HeldAt=C.Position,G+1.5
end
if((C.Position-self.HeldFrom)*h).Magnitude>r then
self.HeldFrom,self.HeldAt=C.Position,G
end
if((C.Position-self.CheckFrom)*h).Magnitude>p then
self.CheckFrom,self.CheckAt=C.Position,G
end
local H=self:Flying()
local I=H and self:Fly(C,D,E)or 0
if E<=i or H and E<=j and I<=k then
self:Dismount()
elseif G-self.CheckAt>o or G-self.HeldAt>q then
self:Dismount()
self.RetryAt=G+30
else
self:Gallop(H or F<=t and math.abs(e.Angle(C,D))<=s)
end
return e.Reins(C,D)
end
function e:Gallop(A)
if os.clock()-self.GallopAt>=u and A~=self.Galloping or self.GallopAt==0 then
self.GallopAt,self.Galloping=os.clock(),A
pcall(self.Game.Call,self.Game,self.Game.MountController.SetRunning,A)
end
end
function e.Angle(z,A)
local B,C=z.CFrame.LookVector*h,(A-z.Position)*h
return math.deg(math.atan2(C:Dot(Vector3.new(-B.Z,0,B.X)),C:Dot(B)))
end
function e.Reins(z,A)
local B=z.CFrame.LookVector*h
local C=(A-z.Position)*h
if B.Magnitude<0.05 or C.Magnitude<0.5 then
return Vector3.zero
end
B=B.Unit
local D=Vector3.new(-B.Z,0,B.X)
local E=e.Angle(z,A)
local F=math.max(math.cos(math.rad(E)),0.3)
return(B*F+D*math.clamp(E/30,-1,1)).Unit
end
function e:Fly(A,B,C)
local D=A.Position
if self.Height and os.clock()<(self.LookAt or 0)then
return self.Height
end
self.LookAt=os.clock()+0.1
local E=((B-D)*h)
E=E.Magnitude>1 and E.Unit or A.CFrame.LookVector*h
local F,G=nil,nil
for _,I in{0,30,60,100}do
if I==0 or I<C then
local J=D+E*I
local K=self.Mover:GroundY(J,60)
local L=self.Game:Call(self.Game.Water.SurfaceOver,J)
K=K and K-3 or L
K=K and L and math.max(K,L)or K
G=G or K
F=K and math.max(F or K,K)or F
end
end
local H=(F or D.Y-20)+math.clamp(C*0.2,12,26)
if C>j and workspace:Raycast(D,E*math.min(70,C),self.Mover.Ray)then
H=math.max(H,D.Y+25)
end
self.Pitch=math.clamp((H-D.Y)*2,-25,40)
self.Height=D.Y-(G or D.Y)
return self.Height
end
function e:HoldCamera()
local _,_,C=self.Game:Character()
if not self.Pitch or not C or not self:Riding()then
return
end
local D=math.rad(self.Pitch/w-v)
local E=C.CFrame.LookVector*h
E=E.Magnitude>0.05 and E.Unit or Vector3.zAxis
local F=E*math.cos(D)+Vector3.new(0,math.sin(D),0)
workspace.CurrentCamera.CFrame=CFrame.lookAlong(C.Position+Vector3.new(0,6,0)-F*x,F)
end
function e:Yield()
self:Rest()
if self.RiddenAt then
self.CheckAt,self.HeldAt=os.clock(),os.clock()
end
end
function e:Rest()
self.Pitch,self.CalledAt=nil,nil
end
function e:Destroy()
self:Rest()
if self.Bound then
d:UnbindFromRenderStep(self.Bind)
end
end
return e
end
a["Core/Guide"]=function()
local d={}
d.__index=d
local e=Vector3.new(1,0,1)
local f=3
local g={AgentRadius=2,AgentHeight=5,AgentCanJump=true,WaypointSpacing=8,Costs={Water=12}}
local h=56
local i=7
local j=0.1
local k=0.6
local l=5
local m=3
local n=450
local o={130,260}
local p={0,35,-35,70,-70}
local q=7
local r=3.5
local s=14
local t=10
local u=1
local v=12
local w=90
local x=10
local y=2
local function z(A,B)
return((A-B)*e).Magnitude
end
function d.new(A,B)
local self=setmetatable({Mover=A,Navigator=B,Version=0,Delay=0},d)
self:Reset()
return self
end
function d:Reset()
self.Version+=1
self.Goal,self.Path,self.Wall,self.ComputingAt=nil,nil,nil,nil
self.ProbeAt,self.ThroughUntil,self.Over,self.Finished=0,0,nil,false
end
function d:Applies()
local B=self.Mover.Game.Player
local C=workspace:GetAttribute("Floor")
return(C==1 or C==2)and workspace:FindFirstChild("Map")~=nil
and B:GetAttribute("InDungeon")==nil
and B:GetAttribute("InSanctuary")==nil
and B:GetAttribute("InVespera")==nil
end
function d:TakeDelay()
local B=self.Delay
self.Delay=0
return B
end
function d:Hit(B,C)
if(C-B).Magnitude<0.01 then
return nil
end
self.Mover:UpdateGround()
local D=workspace:Raycast(B,C-B,self.Mover.Ray)
if D and D.Instance~=workspace.Terrain and D.Normal and math.abs(D.Normal.Y)<k
and not self.Mover:IsCarried(D.Instance)then
return D.Position
end
return nil
end
function d:Probe(B,C)
local D=(C-B)*e
local E=math.min(D.Magnitude,h)
local F=D.Magnitude>0.1 and D.Unit or Vector3.zero
local G,H=B,0
while H<E-0.1 do
local I=math.min(i,E-H)
local J=G+F*I
local K=D.Magnitude-H-I<1 and C.Y
or self.Mover:TravelY(Vector3.new(J.X,G.Y,J.Z),C.Y,I,G)
J=Vector3.new(J.X,K,J.Z)
local L=K>G.Y+f+I and Vector3.new(G.X,K,G.Z)or G
local M=self:Hit(L,J)
if M then
return M
end
G,H=J,H+I
end
return nil
end
function d:Plan(B,C)
local D=self.Navigator
local E=Vector3.new(B.X,B.Y-f,B.Z)
local F=z(C,B)
if F<=n then
local G=self.Mover:GroundY(C,1)
local H=G and Vector3.new(C.X,G-f,C.Z)or C
for I=0,6 do
local J=I*math.pi/3
local K=I==0 and H or H+Vector3.new(math.cos(J),0,math.sin(J))*q
if I==0 or not self:Hit(K+Vector3.new(0,f,0),H+Vector3.new(0,f,0))then
local L=D:Compute(E,K,g)
if L then
L.Complete=true
return L.Length<=F*r+80 and L or nil
end
end
end
end
local G=((C-B)*e).Unit
local H,I=nil,math.huge
for _,K in o do
for _,M in p do
local N=math.rad(M)
local O,P=math.cos(N),math.sin(N)
local Q=Vector3.new(G.X*O+G.Z*P,0,G.Z*O-G.X*P)
local R=K<F and D:Ground(B+Q*K)
local S=R and D:Compute(E,R,g)
local T=S and S.Length+z(C,R)
if S and S.Length<=K*r and T<I then
H,I=S,T
if T<F*1.2 then
return H
end
end
end
if H then
break
end
end
return H
end
function d:Request(B,C)
self.ComputingAt=os.clock()
local D=self.Version
task.spawn(function()
local E,F=pcall(self.Plan,self,B,C)
if self.Version~=D or not self.ComputingAt then
return
end
self:Finish(E and F or nil)
end)
end
function d:Finish(B)
self.Delay+=os.clock()-self.ComputingAt
self.ComputingAt=nil
if B then
B.Index=1
self.Path=B
self.Delay+=B.Length/math.max(self.Mover.Settings.Speed,1)
else
self.Version+=1
self.Climbs=true
end
end
function d:Aim(B,C,D)
local E=os.clock()
if self.Goal and z(C,self.Goal)>math.max(t,z(C,B)*0.15)then
self:Reset()
end
if not self.Goal then
self.Goal,self.Climbs=C,false
end
if E<self.ThroughUntil or not self:Applies()then
return C,"Straight"
end
if self.Over then
return self:PassOver(B,C,D)
end
local F=self.Path
if F then
if F.Index==1 then
local G=math.huge
for H=1,math.min(#F.Points,8)do
local I=z(F.Points[H],B)
if I<G and not self:Hit(B,F.Points[H]+Vector3.new(0,f,0))then
G,F.Index=I,H
end
end
end
while F.Index<=#F.Points and z(F.Points[F.Index],B)<math.max(u,D)do
F.Index+=1
end
if F.Index<=#F.Points then
local G=F.Points[F.Index]+Vector3.new(0,f,0)
local H=(G-B)*e
local I=F.Points[F.Index].Y+f+v
if H.Magnitude>0.1 and B.Y<I and self:Hit(B,B+H.Unit*math.min(H.Magnitude,2+D))then
return B,"Climb"
end
return G,"Follow"
end
self.Path,self.Wall,self.ProbeAt=nil,nil,0
self.Finished=F.Complete==true
end
if self.Finished and z(C,B)<s then
return C,"Straight"
end
if E>=self.ProbeAt then
self.ProbeAt=E+j
self.Wall=self:Probe(B,C)
if self.Wall and not self.ComputingAt and not self.Climbs then
self:Request(B,C)
end
end
if self.ComputingAt and E-self.ComputingAt>m then
self:Finish(nil)
end
if self.Wall and z(self.Wall,B)<=l+D*2 then
if not self.Climbs then
return B,"Wait"
end
self.Climbs=false
self.Over={From=B,Distance=z(self.Wall,B)+2,Until=E+x}
self.Delay+=3
return self:PassOver(B,C,D)
end
return C,"Straight"
end
function d:PassOver(B,C,D)
local E=self.Over
local F=(C-B)*e
if z(B,E.From)>=E.Distance or F.Magnitude<0.5 or os.clock()>E.Until then
self.Over,self.Wall,self.ProbeAt=nil,nil,0
return C,"Straight"
end
local G=math.min(F.Magnitude,l+D*2+1)
local H=F.Unit*G
if not self:Hit(B,B+H)and not self:Hit(B-Vector3.new(0,f-0.5,0),B+H-Vector3.new(0,f-0.5,0))then
return C,"Hold"
end
self.Mover:UpdateGround()
local I=workspace:Raycast(B,Vector3.new(0,f+D,0),self.Mover.Ray)
if I or B.Y-E.From.Y>w then
self:Reset()
self.ThroughUntil=os.clock()+y
return C,"Straight"
end
return B,"Climb"
end
return d
end
a["Core/Steering"]=function()
local d=game:GetService("Players")
local e={}
e.__index=e
local f=Vector3.new(1,0,1)
local g={"Townsfolk","OasisGivers"}
local h=0.25
local i=45
local j=7
local k=2.5
local l=0.6
local m=9
local n=1.1
local o=0.6
local p=6
function e.new(q,r)
return setmetatable({Game=q,Mover=r,ScanAt=0,Bodies={},SideUntil=0,Turns=0},e)
end
function e:Scan(r)
if os.clock()<self.ScanAt then
return
end
self.ScanAt=os.clock()+h
table.clear(self.Bodies)
local function s(t)
local u=t and(t:FindFirstChild("HumanoidRootPart")or t:IsA("Model")and t.PrimaryPart)
if u and(u.Position-r).Magnitude<i then
table.insert(self.Bodies,u)
end
end
for _,u in d:GetPlayers()do
if u~=self.Game.Player then
s(u.Character)
end
end
for _,u in g do
local v=workspace:FindFirstChild(u)
for _,x in v and v:GetChildren()or{}do
s(x)
end
end
local t=workspace:FindFirstChild("Alive")
local u=t and t:FindFirstChild("Mobs")
for _,w in u and u:GetChildren()or{}do
s(w)
end
end
function e:Open(r,s)
self.Mover:UpdateGround()
return workspace:Raycast(r,s*p,self.Mover.Ray)==nil
end
function e:Adjust(r,s,t,u)
if s.Magnitude<0.1 then
return s
end
self:Scan(r)
local v=4+u*l
local w,x=v,nil
for _,z in self.Bodies do
local A=z.Position-r
if z.Parent and math.abs(A.Y)<j and((z.Position-t)*f).Magnitude>m then
A*=f
local B=A:Dot(s)
local C=A-s*B
local D=k+math.min(math.max(z.Size.X,z.Size.Z)/2,8)
if B>0 and B<w and C.Magnitude<D then
w=B
x=C.Magnitude>0.2 and-C.Unit or Vector3.new(-s.Z,0,s.X)
end
end
end
if not x then
return s
end
if self.Side and os.clock()<self.SideUntil and self.Side:Dot(x)<0 then
x= -x
end
local y=n*(1-w/v*0.6)
for _,A in{x,-x}do
local B=(s+A*y).Unit
if self:Open(r,B)then
self.Side,self.SideUntil=A,os.clock()+o
self.Turns+=1
return B
end
end
return s
end
return e
end
a["Core/Manual"]=function()
local d=game:GetService("UserInputService")
local e={}
e.__index=e
local f={"W","A","S","D","Up","Down","Left","Right"}
local g=3
function e.new(h)
return setmetatable({Settings=h,Until=0},e)
end
function e:Active()
if not self.Settings.PauseOnInput then
return false
end
if not d:GetFocusedTextBox()then
for _,j in f do
if d:IsKeyDown(Enum.KeyCode[j])then
self.Until=os.clock()+g
break
end
end
end
return os.clock()<self.Until
end
return e
end
a["Core/Mover"]=function()
local d=game:GetService("RunService")
local e=c("Core/Walker")
local f=c("Core/Navigator")
local g=c("Core/Rider")
local h=c("Core/Guide")
local i=c("Core/Steering")
local j=c("Core/Manual")
local k={}
k.__index=k
local l=3
local m=3
local n=6
local o={40,90,180}
local p={"Alive","Townsfolk","OasisGivers","Temp","ClientEffects","ClientVFX","CruelSunFX","QuestChests","Winter King","Baseplate","Summons","Companions"}
local q=0.3
local r=2
local s=0.7
local t=16
local u=Vector3.new(1,0,1)
local v=23
local w=36
local x=50
local y=1.2
local z=16
local A=8
local B=60
local C=6
function k.new(D,E,F)
local self=setmetatable({},k)
self.Game=D
self.Settings=E
self.Goal=nil
self.Evade=nil
self.WalkWhen=nil
self.NavigateWhen=nil
self.HopWhen=nil
self.Walker=e.new(D)
self.Navigator=f.new(self)
self.Rider=g.new(D,self,F)
self.Guide=h.new(self,self.Navigator)
self.Steering=i.new(D,self)
self.Manual=j.new(F)
self.Yielding=false
self.Hops=0
self.Target=nil
self.Walker.Focus=function(H)
local I=self.Target and self:Navigates()and self.Target()
return I and((I-H.Position)*u).Magnitude<z and I or nil
end
self.Walker.Avoid=function(H,I,...)
if self.Navigator.Roads:Narrow(H)then
return I
end
return self.Steering:Adjust(H,I,...)
end
self.Touched={}
self.Ray=RaycastParams.new()
self.Ray.FilterType=Enum.RaycastFilterType.Include
self.Ray.IgnoreWater=true
self.Ray.RespectCanCollide=true
self.Connections={
d.Heartbeat:Connect(function(H)
self:Update(H)
end),
d.Stepped:Connect(function()
self:UpdateCollision()
end),
}
return self
end
function k:IsMoving()
return self.Goal~=nil or self.Evade~=nil or self.Breathing~=nil
end
function k:Walks()
local _,_,G=self.Game:Character()
if not G or self.Breathing then
return false
end
return self.WalkWhen~=nil and self.WalkWhen(G)==true or not self.Hop and self:Navigates()
end
function k:Navigates()
return self.NavigateWhen~=nil and self.NavigateWhen()==true
end
function k:Seconds(E)
if not self:Navigates()then
return E/self.Settings.Speed
end
return E/(self.Rider:Available()and E>=self.Rider.Settings.MountFrom and w or v)
end
function k:CanStrike(E)
if not self:Walks()or self.Walker.Settled then
return true
end
local _,_,H=self.Game:Character()
local I=(E-H.Position)*Vector3.new(1,0,1)
return I.Magnitude>0.1 and H.CFrame.LookVector:Dot(I.Unit)>s
end
function k:UpdateGround()
local E=workspace:FindFirstChild("Map")
E=E and workspace:GetAttribute("Floor")~=100 and E or nil
local F=E and{"Map","Dungeons","Sanctuaries"}or p
local G=E and{workspace.Terrain}or{}
for _,I in F do
table.insert(G,workspace:FindFirstChild(I))
end
self.Ray.FilterType=E and Enum.RaycastFilterType.Include or Enum.RaycastFilterType.Exclude
self.Ray.FilterDescendantsInstances=G
end
function k:GroundY(E,F)
F=F or 12
self:UpdateGround()
local G=workspace:Raycast(E+Vector3.new(0,F,0),Vector3.new(0,-48-F,0),self.Ray)
if G and not self:IsCarried(G.Instance)then
return G.Position.Y+l,G.Instance
end
return nil
end
function k:IsCarried(E)
local _,_,H=self.Game:Character()
local I=H and H.AssemblyRootPart
return I~=nil and E.AssemblyRootPart==I
end
function k:UpdateSeat(E)
local F=E and E:FindFirstChildOfClass("Humanoid")
if F and E:GetAttribute("Mounted")~=true then
if self.NoSeat~=F then
self.NoSeat=F
F:SetStateEnabled(Enum.HumanoidStateType.Seated,false)
end
if F.Sit then
F.Sit=false
end
elseif self.NoSeat then
self.NoSeat:SetStateEnabled(Enum.HumanoidStateType.Seated,true)
self.NoSeat=nil
end
end
function k:SurfaceY(E)
for _,G in o do
local H,I=self:GroundY(E,G)
if H and H>E.Y then
return H,I
end
end
return nil
end
function k:Crosses(E,F)
self:UpdateGround()
local G=workspace:Raycast(E,F-E,self.Ray)
return G~=nil and G.Instance==workspace.Terrain
end
function k:TravelY(E,F,G,H)
local I=math.min(E.Y,F)
local J,K=self:GroundY(E)
if not J or H and J<=E.Y and self:Crosses(H,E)then
local L,M=self:SurfaceY(E)
if L then
J,K=L,M
end
end
if J and J>E.Y+G+m and K~=workspace.Terrain then
local L=self:GroundY(E,1)
if L and L>=I-n then
J=L
end
end
if not J then
return E.Y
end
return math.max(J,I,E.Y-G)
end
function k:WatchDeath()
local E=self.Game.Player.Character
local F=E and E:FindFirstChildOfClass("Humanoid")
local G=E and E:FindFirstChild("HumanoidRootPart")
if F and G and F.Health>0 then
self.LivedAt=self:IsMoving()and self:Navigates()and G.Position or nil
elseif F and self.LivedAt then
self.Navigator.Regions:Mark(self.LivedAt,"Death")
self.LivedAt=nil
end
end
function k:Update(E)
self:WatchDeath()
self.Yielding=false
if self.Evade and os.clock()>self.Evade.Until then
self.Evade=nil
end
local F=self:IsMoving()and self:Walks()
if not F then
self.Walker:Stop()
self.Navigator.CheckAt=nil
self.Rider:Rest()
end
if not self:IsMoving()or F then
self.Guide:Reset()
end
if not self:IsMoving()then
self.Hop=nil
return
end
if F and self:Navigates()and self.Manual:Active()then
self.Yielding=true
self.Navigator.CheckAt=nil
self.Walker:Release()
self.Rider:Yield()
return
end
if not F and self.Rider.RiddenAt and self.Rider:Riding()and self.Rider:Dismount()then
return
end
local _,_,I=self.Game:Character()
if not I then
return
end
local J
if self.Breathing then
J=I.CFrame.Rotation+self.Breathing.Position
elseif self.Evade then
J=I.CFrame.Rotation+self.Evade.Position
else
J=self.Goal()
if J and self.Hop and self.Hop.To then
J=I.CFrame.Rotation+self.Hop.To
end
end
if J and F and not self.Evade and self:Navigates()then
self:Navigate(J)
elseif J and F then
self.Walker:Step(J)
elseif J then
local K=self.Breathing or self.Evade or self.Hop
self:StepTowards(I,J,E,not K and self.Guide or nil)
self:CheckHop(I,J)
end
end
function k:Navigate(E)
local F,G,H=self.Game:Character()
local I,J=self.Navigator,self.Rider
local K=E.Position-H.Position
local L=(K*u).Magnitude
local M=J:Riding()
if not M and math.abs(K.Y)<=A and(L<=y or self.Walker.Settled and L<=y*2)then
I.CheckAt=nil
self.Walker:Step(E)
return
end
local N,O,P=E.Position,false,L
if not J:Flying()then
N,O,P=I:Steer(H.Position,E.Position,M)
end
if M and not J:Flying()and I.Roads:Narrow(H.Position,x)then
J:Dismount()
end
local Q=J:Update(F,G,H,N or H.Position,P,I.Bend)
if Q then
self.Walker:Ride(Q)
elseif I.Blocked and self.HopWhen and not self.HopWhen()then
I:Reset()
self.Walker:Wait(G)
elseif I.Blocked then
local R=I.HopTo and I.HopTo+Vector3.new(0,l,0)
local S=R and self:DistanceTo(R)/self.Settings.Speed*1.5+2 or C
I:Reset()
self.Hops+=1
self.Hop={From=H.Position,To=R,Until=os.clock()+S}
elseif N and not J.CalledAt then
self.Walker:Step(E,{Point=N,Jump=O,Remaining=P})
else
I.CheckAt=nil
self.Walker:Wait(G)
end
end
function k:CheckHop(E,F)
local G=self.Hop
if not G then
return
end
local H=self:GroundY(E.Position,1)
local I=H~=nil and math.abs(H-E.Position.Y)<n
if os.clock()>G.Until or I and not G.To and((E.Position-G.From)*u).Magnitude>=B
or(E.Position-F.Position).Magnitude<=q then
self.Hop=nil
end
end
function k:StepTowards(E,F,G,H)
local I=self.Settings.Speed*math.min(G,0.1)
local J,K=F.Position,"Straight"
if H then
J,K=H:Aim(E.Position,F.Position,I)
end
local L=J-E.Position
local M=L*u
if K=="Climb"then
E.CFrame=E.CFrame.Rotation+(E.Position+Vector3.new(0,I,0))
elseif K=="Straight"and L.Magnitude<=I then
E.CFrame=F
elseif K~="Wait"then
local N=E.Position+(L.Magnitude<=I and L or L.Unit*I)
if K~="Straight"or M.Magnitude>12 or M.Magnitude>0.5 and self:Crosses(E.Position,J)then
local O=self:TravelY(N,J.Y,I,E.Position)
if K=="Hold"then
O=math.max(O,E.Position.Y)
end
if O>E.Position.Y+I+m then
N=Vector3.new(E.Position.X,E.Position.Y+I,E.Position.Z)
else
N=Vector3.new(N.X,O,N.Z)
end
end
if(K~="Straight"or M.Magnitude>12)and M.Magnitude>0.01 then
E.CFrame=CFrame.lookAlong(N,M)
else
E.CFrame=F.Rotation+N
end
end
E.AssemblyLinearVelocity=Vector3.zero
end
function k:UpdateCollision()
local E=self:IsMoving()and self.Game:Character()or nil
self:UpdateSeat(E)
if E and not self:Walks()then
for _,G in E:GetChildren()do
if G:IsA("BasePart")and G.CanCollide then
G.CanCollide=false
self.Touched[G]=true
end
end
elseif next(self.Touched)then
for F in self.Touched do
F.CanCollide=true
end
table.clear(self.Touched)
end
end
function k:Follow(E)
self.Goal=E
end
function k:Stop()
self.Goal,self.Target=nil,nil
end
function k:EvadeTo(E,F)
local _,_,I=self.Game:Character()
if I then
E=self.Navigator.Roads:Keep(I.Position,E)
end
self.Evade={Position=E,Until=os.clock()+F}
end
function k:DistanceTo(E)
local _,_,H=self.Game:Character()
return H and(H.Position-E).Magnitude or math.huge
end
function k:Arrived(E)
local _,_,H=self.Game:Character()
if H and self:Walks()then
if self:Navigates()and(self.Rider:Riding()or math.abs(H.Position.Y-E.Y)>A)then
return false
end
local I=self:Navigates()and not self.Walker.Settled
return((H.Position-E)*u).Magnitude<=(I and y or r)
end
return self:DistanceTo(E)<=q
end
function k:MoveTo(E,F,G)
local H=self:GroundY(E,G)or self:SurfaceY(E)
local I=H and Vector3.new(E.X,H,E.Z)or E
local J=self:Walks()
local K=os.clock()+self:DistanceTo(I)/(J and t or self.Settings.Speed)*2+5
if J and self:Navigates()then
K+=20
end
self.Guide:TakeDelay()
self:Follow(function()
local _,_,N=self.Game:Character()
return N and N.CFrame.Rotation+I
end)
local L=false
while F()and self.Game:Character()and os.clock()<K do
if self:Arrived(I)then
L=true
break
end
local M=task.wait()
if self.Breathing or self.Yielding then
K+=M
end
K+=self.Guide:TakeDelay()
end
self:Stop()
return L
end
function k:TravelStatus()
if not self:Navigates()then
return"Travel: idle"
elseif self.Yielding then
return"Travel: paused while you move"
elseif self.Hop then
return"Travel: no walkable path here, tweening past it"
elseif self.Rider:Riding()then
return self.Rider:Flying()and"Travel: flying"or"Travel: riding"
elseif self.Navigator.Computing and not self.Navigator.Path then
return"Travel: looking for a way"
elseif self.Rider.CalledAt then
return"Travel: calling mount"
elseif self.Rider.Settings.UseMount and self.Rider.Failures>=2 then
return"Travel: sprinting (no usable mount found)"
end
return"Travel: sprinting"
end
function k:Destroy()
for _,F in self.Connections do
F:Disconnect()
end
self.Goal,self.Evade=nil,nil
self.Walker:Destroy()
self.Rider:Destroy()
self:UpdateCollision()
end
return k
end
a["Core/World"]=function()
local d=game:GetService("CollectionService")
local e=game:GetService("ReplicatedStorage")
local f={}
f.__index=f
local g=({2500,4500,6000})[workspace:GetAttribute("Floor")or 1]or 2500
local h=10
f.Known={
[2]={
Forge=Vector3.new(-683.9,54.6,-1579),
Merchant={Position=Vector3.new(-774.2,57.2,-1606),Shop="Tundra"},
},
[3]={
Forge=Vector3.new(1058.7,5.6,264.2),
Merchant={Position=Vector3.new(1026.9,8.4,254.6),Shop="Desert"},
},
}
f.KnownBosses={
[1]={KingCrab=Vector3.new(912,8,-88)},
}
function f.new(i,j,k,l,m)
return setmetatable({
Game=i,Settings=j,Arena=k,Tower=l,Gates=m,Blacklist={},
Places=f.Known[workspace:GetAttribute("Floor")or 1]or{},
HiddenBosses=f.KnownBosses[workspace:GetAttribute("Floor")or 1]or{},
},f)
end
function f:RangeOrigin()
if self.Tower.Flatten then
local j=self.Tower:Flatten(self:Origin(),Vector3.zero)
return self.Arena:Contains(j)and self.Arena.Gates.Enter.Approach or j
elseif self.Tower:Inside()then
return self.Tower.Gate
end
return self.Arena:Inside()and self.Arena.Gates.Enter.Approach or self:Origin()
end
function f:Distance(j)
local k,l,m=self:Origin(),self.Arena,0
local n=l:Inside()
if self.Tower.Flatten then
k,j,m=self.Tower:Flatten(k,j)
end
if n==l:Contains(j)then
return m+(j-k).Magnitude
end
local o=n and l.Gates.Leave or l.Gates.Enter
local p=n and l.Gates.Enter or l.Gates.Leave
return m+(o.Approach-k).Magnitude+(j-p.Approach).Magnitude
end
function f:FindBoss(j)
for _,l in e.BossSpawns:GetChildren()do
if l:GetAttribute("MobType")==j then
return l
end
end
return nil
end
function f:IsBoss(j)
local k=self.Game:MobData(j)or{}
return k.boss==true or k.miniboss==true or self.HiddenBosses[j]~=nil or self:FindBoss(j)~=nil
end
function f:BossReady(j)
local k=self:FindBoss(j)
if not k or k:GetAttribute("Alive")~=false then
return true,0
end
return false,math.max(math.ceil((k:GetAttribute("RespawnAt")or 0)-self.Game:Now()),0)
end
function f:Origin()
local _,_,l=self.Game:Character()
return l and l.Position or Vector3.zero
end
function f.IsAlive(i)
local j=i.Parent and i:FindFirstChildOfClass("Humanoid")
return j~=nil and j.Health>0 and i:FindFirstChild("HumanoidRootPart")~=nil
end
function f:IsContested(j)
local k=j:GetAttribute("Provoker")
return k~=nil
and k~=self.Game.Player.Name
and self.Game:Now()-(j:GetAttribute("ProvokedAt")or 0)<h
end
function f:IsIgnored(j)
return(self.Blacklist[j]or 0)>os.clock()
end
function f:Ignore(j,k)
self.Blacklist[j]=os.clock()+k
end
function f:SameRoom(j)
local k=self.Tower
return not k.RoomAt or k:RoomAt(j)==k:Here()
end
function f:Unlocks(j)
if not self.Tower.Needs then
return j
end
local k={}
for l in j do
local m=nil
for _,o in self:Areas(l)do
m=self.Tower:Needs(o)
if not m then
break
end
end
k[m or l]=true
end
return k
end
function f:NearestMob(j)
local k=self:Origin()
local l,m=nil,g
for n,o in self.Blacklist do
if o<os.clock()or not n.Parent then
self.Blacklist[n]=nil
end
end
for _,o in workspace.Alive.Mobs:GetChildren()do
if j[o:GetAttribute("MobType")]and not self.Blacklist[o]and f.IsAlive(o)then
local p=(o.HumanoidRootPart.Position-k).Magnitude
if p<m and not self.Gates:Blocks(o.HumanoidRootPart.Position)and self:SameRoom(o.HumanoidRootPart.Position)and not(self.Settings.AvoidContested and self:IsContested(o)and not self:IsBoss(o:GetAttribute("MobType")))then
l,m=o,p
end
end
end
return l
end
function f:Areas(j)
local k=self:RangeOrigin()
local l={}
local function m(n)
if self.Gates:Blocks(n)then
return
end
local o=self.Arena:Contains(n)and self.Arena.Gates.Enter.Approach
if self.Tower.Flatten and not o then
local _,q=self.Tower:Flatten(Vector3.zero,n)
o=q
end
if((o or n)-k).Magnitude<g then
table.insert(l,n)
end
end
local n=false
for _,p in e.BossSpawns:GetChildren()do
if p:GetAttribute("MobType")==j then
n=true
m(p:GetAttribute("Position"))
end
end
if self.HiddenBosses[j]and not n then
n=true
m(self.HiddenBosses[j])
end
local o=not n and e.QuestAreas:FindFirstChild(j)
for _,q in o and o:GetChildren()or{}do
if q.Name~="TowerGate"then
m(q.Value)
end
end
table.sort(l,function(p,q)
return self:Distance(p)<self:Distance(q)
end)
return l
end
function f:AreaDistance(j,k)
local l,m=nil,nil
for _,o in self:Areas(j)do
local p=(o-k).Magnitude
if not l or p<l then
l,m=p,o
end
end
return l,m
end
function f:Dangers(j)
local k={}
for _,m in workspace.Alive.Mobs:GetChildren()do
if f.IsAlive(m)and((self.Game:MobData(m:GetAttribute("MobType"))or{}).level or 0)>=j then
table.insert(k,m.HumanoidRootPart.Position)
end
end
return k
end
function f:CanReach(j)
return#self:Areas(j)>0 or self:NearestMob({[j]=true})~=nil
end
function f:Forge()
local j=workspace:FindFirstChild("TownSquare")or d:GetTagged("TownSquare")[1]
local k=j and j:FindFirstChild("blacksmith")
local l=k and k:FindFirstChild("ForgeSpot")
return l and l.Position or self.Places.Forge
end
function f:Merchant()
local j=self:Origin()
local k,l=self.Places.Merchant,g
for _,n in d:GetTagged("MerchantStall")do
local o=n:FindFirstChild("ShopSpot")
if o and o:IsA("BasePart")and(o.Position-j).Magnitude<l then
k={Position=o.Position,Shop=n:GetAttribute("Shop")}
l=(o.Position-j).Magnitude
end
end
return k
end
function f:MerchantPrice(j)
local k=self:Merchant()
return k and self.Game:Call(self.Game.Merchant.PriceOf,j,k.Shop)
end
function f:Bosses()
local j={}
for _,l in e.BossSpawns:GetChildren()do
local m=l:GetAttribute("MobType")
if#self:Areas(m)>0 then
local n,o=self:BossReady(m)
table.insert(j,{Id=m,Ready=n,Seconds=o,Level=(self.Game:MobData(m)or{}).level or 0})
end
end
for k in self.HiddenBosses do
if#self:Areas(k)>0 then
table.insert(j,{Id=k,Ready=self:NearestMob({[k]=true})~=nil,Seconds=0,Level=(self.Game:MobData(k)or{}).level or 0})
end
end
table.sort(j,function(k,l)
return k.Level<l.Level
end)
return j
end
function f:StandPoint(j,k)
local l=(self:Origin()-j)*Vector3.new(1,0,1)
local m=l.Magnitude>0.5 and l.Unit or Vector3.xAxis
return j+m*k
end
return f
end
a["Core/Places"]=function()
local d={}
d.__index=d
d.Known={
Boards={
Floor1={Town={1602.3,9,-728.9},Beach={804.4,7.6,62.5}},
Floor3={F3_Hades_Board={-11590,-256.4,95}},
},
Beacons={
Floor1={Beach={860,3.8,60},Plateau={2380,58.5,-40},TowerGate={2558,60.6,1255.3}},
Floor2={F2_B1={-840,227,230},F2_B2={672,54,-3440},F2_Tavern={-2349.7,42,-3708.9}},
Floor3={
F3_Town={1182.6,6.2,316},F3_SouthernDunes={-2140,22.8,1770},
F3_DragonRuins={-2070,55.7,180},F3_LastSunGate={-3110,42.8,-1030},
F3_Hades={-11190,-311.1,347},F3_HadesCrossroads={-10538.5,-311.8,-34.9},
F3_HadesRavine={-10389.9,-298.1,-1320.3},
},
},
}
function d.new(e,f,g)
return setmetatable({
Game=e,
Config=f,
Gates=g,
Saved=f:Section("Places",{Boards={},Beacons={}}),
Floor="Floor"..tostring(workspace:GetAttribute("Floor")or 1),
},d)
end
function d:Merge(f,g,h)
local i,j={},self.Saved[f][self.Floor]or{}
for _,l in{d.Known[f][self.Floor]or{},j}do
for m,n in l do
i[m]=Vector3.new(n[1],n[2],n[3])
end
end
local k=false
for l,m in g do
local n=m.Position
if m.Fixed and(not j[l]or(n-i[l]).Magnitude>5)then
j[l]={n.X,n.Y,n.Z}
k=true
end
i[l]=n
end
if k then
self.Saved[f][self.Floor]=j
self.Config:Save()
end
for l,m in i do
if not h and self.Gates:Blocks(m)then
i[l]=nil
end
end
return i
end
function d:Boards()
local f={}
for g,h in self.Game:Call(self.Game.Quests.BoardModels)do
local i=h:FindFirstAncestor("Dungeons")or h:FindFirstAncestor("Sanctuaries")
f[g]={Position=h:GetPivot().Position,Fixed=not i}
end
return self:Merge("Boards",f)
end
function d:Beacons(f)
local g={}
local h=workspace:FindFirstChild("Beacons")
for _,j in h and h:GetChildren()or{}do
local k=self.Game.Beacons.List[j.Name]
if j:IsA("Model")and j.PrimaryPart and k and not k.Stop and not k.Gate then
g[j.Name]={Position=j.PrimaryPart.Position,Fixed=true}
end
end
return self:Merge("Beacons",g,f)
end
return d
end
a["Core/Gates"]=function()
local d={}
d.__index=d
local e={
[2]={{Id="IceOceanGate",Z= -1875}},
}
function d.new(f)
return setmetatable({Game=f,Lines=e[workspace:GetAttribute("Floor")or 1]or{}},d)
end
function d:IsOpen(g)
local h=self.Game.Player:GetAttribute("GatesOpen")
return typeof(h)=="string"and h:find(","..g..",",1,true)~=nil
end
function d:Blocks(g)
for _,i in self.Lines do
if g.Z<i.Z and not self:IsOpen(i.Id)then
local j=self.Game.ZoneGates.Gates[i.Id]
return j and self.Game:Call(self.Game.ZoneGates.BlockedText,j)or"Gate is closed"
end
end
return nil
end
return d
end
a["Core/Travel"]=function()
local d={}
d.__index=d
local e=4.5
local f=5
local g=12
local h=90
local i=60
function d.new(j,k,l,m,n,o)
return setmetatable({
Game=j,
Data=k,
Mover=l,
World=m,
Places=n,
Settings=o,
RetryAt=0,
HomeRetryAt=0,
Jumps=0,
},d)
end
function d:Attribute(k)
return self.Game.Player:GetAttribute(k)
end
local function j(self,l)
local m=self:Attribute(l)
return typeof(m)=="number"and math.max(m-self.Game:Now(),0)or 0
end
function d:Attuned(l)
local m=self.Game.Beacons.List[l]
return m~=nil and(m.Default==true or self.Data:Value(false,"Travel","Beacons",l)==true)
end
function d:Blessed()
return self.Data:Value(false,"FoundSkills","BeaconBlessing")==true
end
function d:SpawnId()
local l=self.Data:Value("","Travel","Spawn")
return l~=""and self:Attuned(l)and l or nil
end
function d:Here()
return(self.Game:Call(self.Game.Beacons.At,self.World:Origin()))
end
function d:Wait()
return math.max(j(self,"BeaconReadyAt"),j(self,"CombatUntil"))
end
function d:IsFree(l,m)
if m==self:SpawnId()then
return true
end
local n=l==self:SpawnId()and j(self,"BeaconOwedUntil")>0
return l~=nil and self:Blessed()and not n
end
function d:Route(l)
local m=self.Mover
local n={Seconds=m:Seconds(m:DistanceTo(l))}
if not self.Settings.FastTravel
or os.clock()<self.RetryAt
or self:Attribute("InDungeon")~=nil
or self:Attribute("InSanctuary")~=nil
or self.World.Tower:Inside()
or self:Attribute("InVespera")~=nil then
return n
end
local o,p=self.Places:Beacons(),self:Here()
local q=n.Seconds-f
local function r(s,t,u)
if u~=p and u~=s and self:Attuned(u)and self:IsFree(s or p,u)then
local v=math.max(t,self:Wait())+e+m:Seconds((o[u]-l).Magnitude)
if v<q then
q=v
n={Seconds=v,To=u,From=s}
end
end
end
for s in o do
r(nil,0,s)
if self:Blessed()and not p then
for t,u in o do
if self:Attuned(t)then
r(t,m:Seconds(m:DistanceTo(u)),s)
end
end
end
end
return n
end
function d:Seconds(l)
return self:Route(l).Seconds
end
function d:Jump(l,m)
local n=self.Places:Beacons()[l.To]
if l.From then
local o=self.Places:Beacons()[l.From]
if not self.Mover:MoveTo(self.World:StandPoint(o,g),m)then
return false
end
end
local o=os.clock()+self:Wait()+2
while m()and self:Wait()>0 and os.clock()<o do
task.wait(0.1)
end
if not m()or self:Wait()>0 or not self:IsFree(self:Here(),l.To)then
return false
end
local p=self.Game:Request("Beacons",{Action="Travel",Id=l.To})
if not p.ok then
self.RetryAt=os.clock()+i
warn("[Ascendia] travel refused:",l.To,p.message)
return false
end
o=os.clock()+15
while m()and os.clock()<o do
if self.Mover:DistanceTo(n)<60 then
self.Jumps+=1
task.wait(2.5)
return true
end
task.wait(0.1)
end
self.RetryAt=os.clock()+i
return false
end
function d:GoTo(l,m,n,o)
local p=self.World.Tower
if p.Connect then
local q=p:Connect(l,n,function(q)
return self:GoTo(q,0,n)
end)
if not q then
return false
end
elseif p:Inside()and not p:Contains(l)and not p:Leave(n)then
return false
end
if p:Inside()and p.Approach and not p:Approach(l,n)then
return false
end
local q=self.World.Arena
local r=q:Inside()
if r~=q:Contains(l)and q.HasBeacons then
local s=self:Route(l)
local t=s.To and self.Places:Beacons()[s.To]
if t and q:Contains(t)==q:Contains(l)then
self:Jump(s,n)
end
r=q:Inside()
end
if r~=q:Contains(l)then
local s=r and q.Gates.Leave or q.Gates.Enter
if not self:GoTo(s.Approach,0,n)or not q:Cross(s,n)then
return false
end
end
local s=self:Route(l)
if s.To then
self:Jump(s,n)
end
if self.Mover:Navigates()then
m=math.max(m-1,0)
end
return n()and self.Mover:MoveTo(self.World:StandPoint(l,m),n,o)
end
function d:UseBeacon(l,m)
local n=self.Places:Beacons()[l]
if not n or not self:GoTo(n,g,m)then
return false
end
local o=self.Places:Beacons()[l]
if(o-n).Magnitude>3 and not self:GoTo(o,g,m)then
return false
end
local p=self.Game:Request("Beacons",{Action="Attune",Id=l})
if p.ok then
task.wait(typeof(p.scene)=="number"and p.scene+0.5 or 0.5)
end
return self:Attuned(l)and self:SpawnId()==l
end
function d:SettleHere(l)
if not self.Settings.AutoHome or os.clock()<self.HomeRetryAt then
return
end
local m,n=nil,h
for o,p in self.Places:Beacons()do
local q=self.Mover:DistanceTo(p)
if q<n then
m,n=o,q
end
end
if m and m~=self:SpawnId()and not self:UseBeacon(m,l)then
self.HomeRetryAt=os.clock()+i
end
end
return d
end
a["Core/Arena"]=function()
local d={}
d.__index=d
local e,f=Vector2.new(4800,-2530),Vector2.new(5830,-1460)
d.Gates={
Enter={Model="WorldGate",Approach=Vector3.new(2256.4,13.2,849.6)},
Leave={Model="ArenaGate",Approach=Vector3.new(5353.3,50.4,-1759)},
}
function d.new(g,h)
return setmetatable({Game=g,Mover=h,Floor=workspace:GetAttribute("Floor")or 1},d)
end
function d:Contains(h)
return self.Floor==1
and h.X>=e.X and h.X<=f.X
and h.Z>=e.Y and h.Z<=f.Y
end
function d:Inside()
local _,_,j=self.Game:Character()
return j~=nil and self:Contains(j.Position)
end
function d:Cross(h,i)
local j=self:Inside()
local k=workspace:FindFirstChild("ArenaPortals")
local l=k and k:FindFirstChild(h.Model)
local m=l and l:FindFirstChild("PortalSurface")
local _,_,p=self.Game:Character()
if not m or not p then
return false
end
local q=m.CFrame.LookVector
local r=(p.Position-m.Position):Dot(q)>0 and 1 or-1
local s=m.Position-q*r*6
local t=Vector3.new(s.X,p.Position.Y,s.Z)
self.Mover:Follow(function()
local _,_,w=self.Game:Character()
return w and self:Inside()==j and w.CFrame.Rotation+t or nil
end)
local u=os.clock()+8
while i()and self:Inside()==j and self.Game:Character()and os.clock()<u do
task.wait()
end
self.Mover:Stop()
task.wait(1.5)
return self:Inside()~=j
end
return d
end
a["Core/Underworld"]=function()
local d={}
d.__index=d
d.HasBeacons=true
local e= -8800
local f=12
d.Gates={
Enter={
Host="Hades Descent",Veil="ToHades",
Approach=Vector3.new(-3705,29,95),
Path={Vector3.new(-3850,30,104),Vector3.new(-3975,16,106)},
},
Leave={
Host="Hades",Veil="ToSands",
Approach=Vector3.new(-11620,-264,85),
Path={Vector3.new(-12108,-298,78)},
},
}
function d.new(g,h)
return setmetatable({Game=g,Mover=h},d)
end
function d:Contains(h)
return h.X<e
end
function d:Inside()
local _,_,j=self.Game:Character()
return j~=nil and self:Contains(j.Position)
end
local function g(h,...)
for _,j in{...}do
h=h and h:FindFirstChild(j)
end
return h
end
function d:Cross(i,j)
local k=self:Inside()
for _,m in i.Path do
if not self.Mover:MoveTo(m,j)then
return false
end
end
task.wait(0.5)
local l=g(workspace,"Hollow Sands","Outer wastes",i.Host,i.Veil,"Veil")
local m=l and l:FindFirstChildOfClass("ProximityPrompt")
if not m then
return false
end
fireproximityprompt(m)
local n=os.clock()+f
while j()and self:Inside()==k and os.clock()<n do
task.wait(0.1)
end
if self:Inside()==k then
return false
end
task.wait(3)
return true
end
return d
end
a["Core/Breath"]=function()
local d={}
d.__index=d
local e,f=0.35,0.97
local g=1.2
local h=25
function d.new(i,j,k)
local self=setmetatable({Game=i,Body=j,Mover=k,Running=true,Refills=0},d)
task.spawn(function()
while self.Running do
local m,n=pcall(self.Update,self)
if not m then
warn("[Ascendia] oxygen:",n)
self.Mover.Breathing=nil
end
task.wait(0.1)
end
end)
return self
end
function d:Update()
local j,_,l=self.Game:Character()
local m=j and j:GetAttribute("Oxygen")
if not self.Body.Holder or typeof(m)~="number"then
self.Mover.Breathing=nil
return
end
local n=self.Mover.Breathing
if n then
if m>=f or os.clock()>n.Until then
self.Mover.Breathing=nil
return
end
elseif m>e then
return
end
local o=self.Game:Call(self.Game.Water.SurfaceOver,l.Position)
if o then
if not n then
self.Refills+=1
n={Until=os.clock()+h}
end
n.Position=Vector3.new(l.Position.X,o+g,l.Position.Z)
self.Mover.Breathing=n
end
end
function d:Destroy()
self.Running=false
self.Mover.Breathing=nil
end
return d
end
a["Core/Session"]=function()
local d=game:GetService("HttpService")
local e=c("Core/Keys")
local f={}
f.__index=f
f.ScriptPath="AscendiaOnline/AscendiaOnline.luau"
f.ScriptUrls={
"https://raw.githubusercontent.com/C14220191/AscendiaOnlineScript/main/AscendiaOnline.luau",
"https://github.com/C14220191/AscendiaOnlineScript/raw/main/AscendiaOnline.luau",
"https://cdn.jsdelivr.net/gh/C14220191/AscendiaOnlineScript@main/AscendiaOnline.luau",
}
local g=20
local h=170
local i=300
local j=Enum.KeyCode.F15
local k=[[
if game.GameId ~= %d or getgenv().AscendiaBooting then return end
getgenv().AscendiaBooting = true
if not game:IsLoaded() then game.Loaded:Wait() end
local players = game:GetService("Players")
while not players.LocalPlayer do task.wait() end
local player = players.LocalPlayer
local function ready()
	local character = player.Character
	return player:GetAttribute("ActiveSlot") ~= nil
		and player:GetAttribute("InSlotMenu") ~= true
		and player:GetAttribute("ChoosingSlot") ~= true
		and player:FindFirstChild("Data") ~= nil
		and workspace:FindFirstChild("Alive") ~= nil
		and character ~= nil and character:FindFirstChild("HumanoidRootPart") ~= nil
end
local since = os.clock() -- harus siap 5 detik berturut-turut (menu slot bisa muncul belakangan)
while os.clock() - since < 5 do
	if not ready() then since = os.clock() end
	task.wait(0.25)
end
getgenv().AscendiaBooting = nil
getgenv().AscendiaResume = game:GetService("HttpService"):JSONDecode(%q)
local path, urls = %q, %q
local function compile(source) -- halaman error atau unduhan terpotong tidak lolos
	return source and source ~= "" and loadstring(source, "AscendiaOnline") or nil
end
local run = compile(isfile and readfile and isfile(path) and readfile(path))
for _ = 1, 3 do -- unduhan bisa gagal sesaat setelah pindah server
	for url in urls:gmatch("[^ ]+") do
		if run then break end
		local ok, body = pcall(game.HttpGet, game, url)
		run = compile(ok and body)
	end
	if run then break end
	task.wait(3)
end
if not run then
	getgenv().AscendiaResume = nil
	return warn("[Ascendia] could not download the script to resume")
end
run()
]]
function f.new(l,m,n)
local self=setmetatable({
Game=l,Settings=m,Capture=n,Queued=false,
},f)
self.Connection=l.Player.OnTeleport:Connect(function(p)
self:OnTeleport(p)
end)
self.Inputs,self.InputAt,self.IdleFor=0,-math.huge,0
self.IdleConnection=l.Player.Idled:Connect(function(p)
self:OnIdle(p)
end)
return self
end
function f:OnIdle(m)
self.IdleFor=m
if not self.Settings.SendInput or os.clock()-self.InputAt<g then
return
end
self.InputAt=os.clock()
self.Inputs+=1
local n=m<h and pcall(function()
local n=game:GetService("VirtualUser")
local o=workspace.CurrentCamera.CFrame
n:CaptureController()
n:Button2Down(Vector2.zero,o)
task.wait(0.1)
n:Button2Up(Vector2.zero,o)
end)
if not n then
e.Tap(j)
end
end
function f:InputStatus()
if not self.Settings.SendInput then
return"Input is off"
elseif self.IdleFor>=i and os.clock()-self.InputAt<i then
return"Input is not accepted here, turn on the rejoin option below"
elseif self.Inputs==0 then
return"Sends input after 2 idle minutes"
end
return("Inputs sent: %d, last %d min ago"):format(self.Inputs,(os.clock()-self.InputAt)//60)
end
function f:CanResume()
return queue_on_teleport~=nil
end
function f:AntiAfk()
return self.Game.Player:GetAttribute("AutoRejoin")==true
end
function f:SetAntiAfk(m)
self.Game:Call(self.Game.Settings.Set,"AutoRejoin",m)
end
function f:Status()
if self.Failed then
return"Last teleport failed"
elseif not self:AntiAfk()then
return self.Settings.SendInput and"Rejoin is off"or"Anti AFK is off: Roblox kicks after 20 idle minutes"
elseif self.Settings.Resume and not self:CanResume()then
return"Rejoins at 17 idle minutes, but cannot resume: this executor has no queue_on_teleport"
end
return"Rejoins at 17 idle minutes"..(self.Settings.Resume and", then resumes features"or"")
end
function f:OnTeleport(m)
self.Failed=m==Enum.TeleportState.Failed
if not self.Failed and not self.Queued and self.Settings.Resume and self:CanResume()then
self.Queued=true
local n=d:JSONEncode(self.Capture())
queue_on_teleport(k:format(game.GameId,n,f.ScriptPath,table.concat(f.ScriptUrls," ")))
end
end
function f:Destroy()
self.Connection:Disconnect()
self.IdleConnection:Disconnect()
end
return f
end
a["Features/Feature"]=function()
local d=c("Core/World")
local e=0.5
local f=0.3
local g={}
g.__index=g
function g.extend(h,i)
local j=setmetatable({},{__index=g})
j.__index=j
j.Name=h
j.Priority=i
return j
end
function g.init(h,i,j)
return setmetatable({
App=i,
Settings=j,
Enabled=false,
Run=0,
Status="OFF",
OnChanged=function()end,
},h)
end
function g:SetStatus(i,...)
self.Status=select("#",...)>0 and i:format(...)or i
end
function g:Start()
if self.Enabled then
return
end
self.Enabled=true
self.Run+=1
local i=self.Run
local function j()
return self.Enabled and self.Run==i
end
local function k()
return j()and not self:Interrupted()
end
self:SetStatus("Starting...")
self:OnStart()
self.OnChanged(true)
task.spawn(function()
while j()do
if self:Interrupted()then
self:SetStatus("Paused: %s",self.App.Body.Urgent.Name)
task.wait(0.1)
continue
end
local l,m=pcall(self.Step,self,k)
local n=self.App.Body.Holder==self
self:ReleaseBody()
if not l then
warn(("[Ascendia] %s: %s"):format(self.Name,tostring(m)))
self:SetStatus("Error: %s",tostring(m))
m=3
end
local o=tonumber(m)or 0.1
if n and o<=e and j()then
self.App.Body:Reserve(self,o+f)
end
local p=os.clock()+o
repeat
task.wait(0.05)
until os.clock()>=p or not j()
end
end)
end
function g:Interrupted()
local i=self.App.Body.Urgent
return i~=nil and i~=self
end
function g:Stop(i)
if i and self:Interrupted()then
return
end
if self.Enabled then
self.Enabled=false
self:SetStatus(i or"OFF")
self.OnChanged(false)
end
end
function g:OnStart()end
function g:Step(i)
error("Step is not implemented")
end
function g:TakeBody(i)
if not self.RunsTutorial and self.App.Tutorial:Blocks()then
self:SetStatus(self.App.MainQuest.Enabled and"Waiting for the tutorial to finish"or"Turn on Auto Main Quest to finish the tutorial first")
task.wait(1)
return false
end
if self.App.Body.Holder~=self then
self:SetStatus("Waiting for another feature...")
end
if not self.App.Body:Acquire(self,i)then
return false
end
if self.App.Loot:HasChest()and self.App.Game:Character()then
self:SetStatus("Opening reward chest...")
self.App.Loot:OpenChests(i)
end
return i()
end
function g:UntilChest(i)
return function()
return i()and not self.App.Loot:HasChest()
end
end
function g:ReleaseBody()
if self.App.Body.Holder==self then
self.App.Mover:Stop()
end
self.App.Body:Release(self)
end
function g:MustYield()
return self.App.Body:ShouldYield(self)
end
function g:ReadyToFight(i)
local j=self.App
if not j.Game:Character()then
self:SetStatus("Waiting for respawn...")
task.wait(1)
return false
end
if j.Game.Player.Character:GetAttribute("Mounted")then
local k=j.Mover
if not k:Navigates()then
if k.Rider.RiddenAt then
k.Rider:Dismount()
end
self:SetStatus("Dismount first")
task.wait(1)
return false
end
end
if j.Fighter:NeedsRest()then
self:SetStatus("Low HP, recovering to %d%%...",math.round(j.Fighter:ResumeRatio()*100))
j.Fighter:Recover(function()
return i()and not self:MustYield()
end)
return false
end
return true
end
function g:Hunt(i,j,k)
if not self:ReadyToFight(k)then
return
end
i=self.App.World:Unlocks(i)
local l=self.App.World:NearestMob(i)
if not l then
self:Patrol(i,j,k)
return
end
return self:Fight(l,j,k)
end
function g:Fight(i,j,k,l)
local m=self.App
if not self:ReadyToFight(k)or not d.IsAlive(i)then
return
end
self.Fought=i:GetAttribute("MobType")
self:SetStatus("%s: fighting %s",j,self.Fought)
local n=m.Fighter:Kill(i,k,l)
if n=="Killed"then
m.Loot:CollectDrops(k)
elseif n=="Stuck"then
m.World:Ignore(i,60)
end
return n
end
function g:Patrol(i,j,k)
local l={}
for m in i do
if not self.App.World:BossReady(m)and next(i,next(i))then
continue
end
for _,o in self.App.World:Areas(m)do
if self.App.Tower.Needs and self.App.Tower:Needs(o)then
continue
end
table.insert(l,{Mob=m,Position=o,Distance=self.App.World:Distance(o)})
end
end
table.sort(l,function(m,n)
return m.Distance<n.Distance
end)
for _,n in l do
if not k()or self:MustYield()or self.App.World:NearestMob(i)then
return
end
self:SetStatus("%s: searching for %s",j,n.Mob)
self.App.Travel:GoTo(n.Position,0,function()
return k()and not self.App.World:NearestMob(i)
end)
local o=self.App.Tower
local p=o.Notice and o.Connect and o:Notice()
if p and k()then
self:SetStatus("%s: %s",j,p)
end
task.wait(0.5)
end
task.wait(1)
end
return g
end
a["Features/ServerHop"]=function()
local d=game:GetService("HttpService")
local e=game:GetService("Players")
local f=c("Features/Feature")
local g=f.extend("Server Hop",10)
local h=6
local i=3
local j=60
local k=5
local l="https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100&cursor=%s"
local m=45
function g.new(n,o)
return f.init(g,n,o)
end
function g:Joinable()
local o,p={},""
for _=1,k do
local r,s=pcall(function()
return d:JSONDecode(game:HttpGet(l:format(game.PlaceId,p)))
end)
if not r or typeof(s)~="table"or typeof(s.data)~="table"then
return nil
end
for _,u in s.data do
o[u.id]=true
end
p=s.nextPageCursor
if typeof(p)~="string"then
return o
end
end
return nil
end
function g:Quieter(o,p)
local q,r={},0
for _,t in o.Servers or{}do
local u=tostring(t.K):gsub("^F%d+_","")
if t.F==o.Floor and not t.H and(not p or p[u])and t.N<t.M and t.N+1<#e:GetPlayers()then
local v=tonumber(t.q)
if self.Settings.MaxPing>0 and(not v or v>self.Settings.MaxPing)then
r+=1
else
table.insert(q,t)
end
end
end
table.sort(q,function(s,t)
if s.N~=t.N then
return s.N<t.N
end
return(tonumber(s.q)or math.huge)<(tonumber(t.q)or math.huge)
end)
return q,r
end
function g:OnStart()
self.App.Body.Urgent=self
end
function g:Stop(o)
f.Stop(self,o)
if self.App.Body.Urgent==self then
self.App.Body.Urgent=nil
end
end
function g:InCombat()
return(self.App.Game.Player:GetAttribute("CombatUntil")or 0)>self.App.Game:Now()
end
function g:LeaveCombat(o)
local p=self.App
local q=os.clock()+j
local r,s=p.Fighter:HealthRatio(),false
while o()and self:InCombat()and os.clock()<q do
self:SetStatus("Leaving combat first...")
local t=p.Fighter:HealthRatio()
if not s or t<r-0.01 then
local u=p.Fighter:QuietSpot(s)or p.Fighter:QuietSpot()
if u then
p.Mover:MoveTo(u,o)
end
s,t=true,p.Fighter:HealthRatio()
end
r=t
task.wait(0.25)
end
end
function g:Step(o)
if not self:TakeBody(o)then
return
end
self:LeaveCombat(o)
self:SetStatus("Reading the server list...")
local p=self.App.Game
local q=p:Request("Servers",{Action="List"})
if not q.ok then
self:Stop(tostring(q.message or"The server list could not be read"))
return
end
local r,s=self:Quieter(q,self:Joinable())
local t,u=1,s>0 and("No quieter server within %d ms (%d farther away)"):format(self.Settings.MaxPing,s)
or"This is already the quietest server"
for _=1,h do
local w=r[t]
if not w or not o()then
break
end
self:LeaveCombat(o)
local x=("%s (%d/%d players, %s ms)"):format(tostring(w.C or"server"),w.N,w.M,tostring(w.q or"?"))
self:SetStatus("Joining "..x)
local y=p:Request("Servers",{Action="Join",Server=w.K})
if y.ok then
self:SetStatus("Traveling to "..x)
local z=os.clock()+m
while o()and os.clock()<z do
task.wait(0.25)
end
u="The journey did not start, try again"
break
end
local z=tostring(y.message or"refused")
u=x..": "..z
self:SetStatus(u)
if not z:lower():find("wait")and not z:lower():find("combat")then
t+=1
end
task.wait(i)
end
self:Stop(u)
end
function g:Summary()
return("This server: %d/%d players"):format(#e:GetPlayers(),e.MaxPlayers)
end
return g
end
a["Core/Performance"]=function()
local d=game:GetService("Lighting")
local e=game:GetService("RunService")
local f={}
f.__index=f
local g=1500
local h={Enabled=false}
local i={Enabled=false,Transparency=NumberSequence.new(1)}
local j={
HideEffects={
ParticleEmitter={Enabled=false,Lifetime=NumberRange.new(0)},
Trail=i,Beam=i,
Smoke=h,Fire=h,Sparkles=h,
Explosion={Visible=false},
BloomEffect=h,BlurEffect=h,SunRaysEffect=h,DepthOfFieldEffect=h,ColorCorrectionEffect=h,
},
NoShadows={
PointLight=h,SpotLight=h,SurfaceLight=h,
Lighting={GlobalShadows=false},
Part={CastShadow=false},
},
SimpleMaterials={
Part={Material=Enum.Material.SmoothPlastic,Reflectance=0},
Terrain={WaterWaveSize=0,WaterWaveSpeed=0,WaterReflectance=0},
},
HideTextures={
Decal={Transparency=1},Texture={Transparency=1},
},
}
function f.new(k)
local self=setmetatable({Settings=k,Saved={},Connections={},Fps=0,Running=true},f)
for _,n in{workspace,d}do
table.insert(self.Connections,n.DescendantAdded:Connect(function(o)
for p in self.Saved do
self:Change(p,o)
end
end))
table.insert(self.Connections,n.DescendantRemoving:Connect(function(o)
self:Forget(o)
end))
end
local m,n=0,os.clock()
table.insert(self.Connections,e.Heartbeat:Connect(function()
m+=1
if os.clock()-n>=1 then
self.Fps=math.round(m/(os.clock()-n))
m,n=0,os.clock()
end
end))
return self
end
function f:Change(l,m)
local n,o=j[l],self.Saved[l]
local p=n[m.ClassName]or m:IsA("BasePart")and m.ClassName~="Terrain"and n.Part
if not p or o[m]then
return
end
local q={}
o[m]=q
for r,s in p do
q[r]=m[r]
m[r]=s
end
end
local function k(l,m)
for n,o in m do
l[n]=o
end
end
function f:Forget(m)
for _,o in self.Saved do
local p=o[m]
if p then
o[m]=nil
k(m,p)
end
end
end
function f:Enable(m)
local n={}
self.Saved[m]=n
self:Change(m,d)
task.spawn(function()
for _,p in{workspace,d}do
for q,r in p:GetDescendants()do
if q%g==0 then
task.wait()
end
if self.Saved[m]~=n then
return
end
if r:IsDescendantOf(p)then
self:Change(m,r)
end
end
end
end)
end
function f:Disable(m)
local n=self.Saved[m]
self.Saved[m]=nil
for o,p in n do
k(o,p)
end
end
function f:Apply()
if not self.Running then
return
end
for m in j do
if self.Settings[m]and not self.Saved[m]then
self:Enable(m)
elseif not self.Settings[m]and self.Saved[m]then
self:Disable(m)
end
end
self:LimitFps(self.Settings.LimitFps and self.Settings.MaxFps or nil)
self:SetRendering(not self.Settings.NoRendering)
end
function f:LimitFps(m)
if not setfpscap or m==self.Limit then
return
end
if not self.Limit then
self.OriginalFps=getfpscap and getfpscap()or 60
end
self.Limit=m
setfpscap(m or self.OriginalFps)
end
function f:SetRendering(m)
if m~=not self.Dark then
self.Dark=not m
e:Set3dRenderingEnabled(m)
end
end
function f:Status()
local m=("FPS: %d"):format(self.Fps)
if not setfpscap then
return m.."  |  This executor cannot limit FPS"
end
return m..(self.Limit and("  |  Limit: %d"):format(self.Limit)or"")
end
function f:Destroy()
self.Running=false
for _,n in self.Connections do
n:Disconnect()
end
for m in table.clone(self.Saved)do
self:Disable(m)
end
self:LimitFps(nil)
self:SetRendering(true)
end
return f
end
a["Core/Codes"]=function()
local d=game:GetService("HttpService")
local e=game:GetService("ReplicatedStorage")
local f={}
f.__index=f
f.ListUrl="https://raw.githubusercontent.com/C14220191/AscendiaOnlineScript/main/codes.json"
local g={
REWORK=true,["100CCU"]=true,FLOOR2=true,ICEDRAGON=true,SUBARU=true,
GLOOMWEAVER=true,RELEASE=true,IBY=true,TACO=true,
}
local h=2.5
local i=10
local j=3
local k=120
local l=1800
function f.new(m,n,o,p)
local self=setmetatable({
Game=m,Data=n,Settings=o,OnExpired=p,
List={},Results={},Running=true,Busy=false,NextCheck=0,Message="Not checked yet",
},f)
task.spawn(function()
while self.Running do
if self.Settings.Auto and os.clock()>=self.NextCheck then
self:RedeemAll()
end
task.wait(1)
end
end)
return self
end
function f:FromGame()
local n={}
local o=e.Modules.Data:FindFirstChild("UpdateLog")
local p,q=pcall(function()
return o and self.Game:Load(o)
end)
for _,s in p and q and q.Entries or{}do
for _,u in s.Sections or{}do
for _,w in(u.Title=="Codes"or u.Title=="Code")and u.Lines or{}do
local x,y=w:match("^(%w+) %- (.+)$")
if x and not g[x:upper()]then
local z=y:lower()
table.insert(n,{Code=x,Reward=y,Boost=z:find("hour")~=nil or z:find("minute")~=nil})
end
end
end
end
return n
end
function f:FromOnline()
local n,o=pcall(function()
return d:JSONDecode(game:HttpGet(f.ListUrl))
end)
self.Offline=not n or typeof(o)~="table"
return self.Offline and{}or o
end
function f:Refresh()
local n,o={},{}
for _,q in{self:FromOnline(),self:FromGame()}do
for _,s in q do
local t=typeof(s)=="table"and typeof(s.Code)=="string"and s.Code:upper()
if t and not o[t]then
o[t]=true
table.insert(n,{Code=t,Reward=tostring(s.Reward or"unknown reward"),Boost=s.Boost==true,Expired=s.Expired==true})
end
end
end
self.List=n
end
function f:IsRedeemed(n)
return self.Data:Node("RedeemedCodes",n)~=nil
end
function f:IsExpired(n)
return n.Expired or table.find(self.Settings.Expired,n.Code)~=nil
end
function f:Pending()
local n,o={},0
for _,q in self.List do
if not self:IsExpired(q)and not self:IsRedeemed(q.Code)and not self.Results[q.Code]then
if q.Boost and not self.Settings.IncludeBoosts then
o+=1
else
table.insert(n,q)
end
end
end
return n,o
end
function f:Send(n)
local o=nil
self.Game:Call(self.Game.Settings.Redeem,n,function(p,q)
o={Ok=p==true,Message=tostring(q or(p and"Redeemed"or"Not valid"))}
end)
local p=os.clock()+i
while self.Running and not o and os.clock()<p do
task.wait(0.1)
end
if not o or o.Message:find("reach the server")then
return nil,"No answer from the server"
end
return o.Ok,o.Message
end
local function m(n,o)
if n~=false then
return nil
elseif o:find("Slow down")then
return h*2
elseif o:find("Too many tries")then
return math.min((tonumber(o:match("(%d+)s"))or 60)+1,k)
end
return nil
end
function f:Redeem(o)
local p,q=self:Send(o.Code)
for _=2,j do
local s=m(p,q)
if not s or not self.Running then
break
end
if s>h*2 then
self.Message=("Too many tries, continuing in %ds"):format(s)
end
local t=os.clock()+s
while self.Running and os.clock()<t do
task.wait(0.5)
end
if self.Running then
p,q=self:Send(o.Code)
end
end
if p==nil or m(p,q)then
return false
end
if not p and q:find("expired")then
table.insert(self.Settings.Expired,o.Code)
self.OnExpired()
end
self.Results[o.Code]={Ok=p,Text=p and o.Reward or q}
return p
end
function f:RedeemAll()
if self.Busy then
return
end
self.Busy=true
self.NextCheck=os.clock()+l
local o,p=pcall(function()
self.Message="Loading the code list..."
self:Refresh()
local o,p=self:Pending(),0
for q,r in o do
if not self.Running then
return
end
self.Message=("Trying %s (%d/%d)"):format(r.Code,q,#o)
if self:Redeem(r)then
p+=1
end
task.wait(h)
end
self.Message=#self.List==0 and"Could not load the code list"
or#o==0 and"No new codes"or("Done: %d new rewards"):format(p)
end)
if not o then
self.Message="Error: "..tostring(p)
warn("[Ascendia] codes:",p)
end
self.Busy=false
end
function f:Status()
local o,p,q={"Status: "..self.Message},0,0
for _,s in self.List do
if self:IsRedeemed(s.Code)then
p+=1
elseif self:IsExpired(s)then
q+=1
end
end
local _,s=self:Pending()
if#self.List>0 then
table.insert(o,("%d known codes: %d used on this account, %d expired"):format(#self.List,p,q))
end
if self.Offline then
table.insert(o,"Online code list unavailable, using only the codes listed in the game")
end
if s>0 then
table.insert(o,("%d timed boosts skipped"):format(s))
end
for _,u in self.List do
local v=self.Results[u.Code]
if v then
table.insert(o,("%s: %s"):format(u.Code,v.Text))
end
end
return table.concat(o,"\n")
end
function f:Destroy()
self.Running=false
end
return f
end
a["Core/Support"]=function()
local d=game:GetService("StarterGui")
local e=c("Core/Keys")
local f={}
local g={
{"setthreadidentity","the script may not start"},
{"fireproximityprompt","dungeon doors, the Hades gate and some visit quests will not work"},
{"readfile","choices are not remembered"},
{"writefile","choices are not saved"},
{"isfolder","choices are not saved"},
{"makefolder","choices are not saved"},
{"setfpscap","the FPS limit will not work"},
{"queue_on_teleport","no resume after rejoin"},
}
function f.Status()
local h,i=getgenv(),{}
for _,k in g do
if h[k[1]]==nil then
table.insert(i,("Missing %s: %s"):format(k[1],k[2]))
end
end
if not e.Available()then
table.insert(i,"Virtual keys are blocked: no sprint or dash, and the tutorial sprint step needs you")
end
return#i==0 and"Executor: all needed functions found"or table.concat(i,"\n")
end
function f.Notify(h)
warn("[Ascendia]",h)
pcall(d.SetCore,d,"SendNotification",{Title="Ascendia Online",Text=h,Duration=15})
end
return f
end
a["Core/Tower"]=function()
local d={}
d.__index=d
d.Gate=Vector3.new(2555,87,1444.3)
d.Folder="Dungeons"
local e="RootHalls"
local f,g=Vector2.new(-700,-7000),Vector2.new(5300,-5000)
local h=480
local i={entry=true,path=true,junction=true,exit=true,arrival=true,hall=true,boss=true}
local j=9
local k=26
local l=3
function d.new(m,n)
local self=setmetatable({Game=m,Mover=n,Notice=nil},d)
local p=game:GetService("ReplicatedStorage"):FindFirstChild("DungeonNotice")
if p then
self.Connection=p.OnClientEvent:Connect(function(q)
self.Notice=tostring(q)
end)
end
return self
end
function d:Contains(n)
return(workspace:GetAttribute("Floor")or 1)==1
and n.X>=f.X and n.X<=g.X
and n.Z>=f.Y and n.Z<=g.Y
end
function d:Inside()
return self.Game.Player:GetAttribute("InDungeon")==e
end
function d:InLower()
local _,_,p=self.Game:Character()
return p~=nil and self:Contains(p.Position)and p.Position.Y<h
end
function d:Map()
local _,_,p=self.Game:Character()
local q=workspace:FindFirstChild("Dungeons")
local r,s=nil,math.huge
for _,u in q and p and q:GetChildren()or{}do
if u.Name:find(e,1,true)then
local v=(u:GetPivot().Position-p.Position).Magnitude
if v<s then
r,s=u,v
end
end
end
return r
end
local function m(n,o)
local p={}
for _,r in o and o:GetChildren()or{}do
local s=tonumber(r.Name:match("^(%d+)_"))
if s and r:IsA("Model")and i[r:GetAttribute("Role")]then
table.insert(p,{Number=s,Position=r:GetPivot().Position})
end
end
table.sort(p,function(q,r)
return q.Number<r.Number
end)
for _,r in p do
table.insert(n,r.Position)
end
end
function d:Route()
local o,p=self:Map(),{}
if not o then
return p
end
if not self:InLower()then
m(p,o:FindFirstChild("Maze"))
return p
end
local q=o:FindFirstChild("MossGallery")
m(p,q)
local r=q and q:FindFirstChild("Descent")
for s=1,j do
local t=r and r:FindFirstChild("Landing"..s,true)
local u=t and t:FindFirstChild("Collide_1",true)
if u then
table.insert(p,u.Position+Vector3.new(0,1,0))
end
end
local s=q and q:FindFirstChild("BossHollow")
if s then
local t=s:GetPivot().Position
table.insert(p,t+Vector3.new(0,1,78))
table.insert(p,t+Vector3.new(0,1,0))
end
return p
end
local function n(o,p)
local q,r=nil,math.huge
for s,t in o do
local u=(t-p).Magnitude
if u<r then
q,r=s,u
end
end
return q
end
function d:Walk(p,q)
local r=self:Route()
local _,_,u=self.Game:Character()
if#r==0 or not u then
task.wait(1)
return false
end
local v,w=n(r,p),n(r,u.Position)
local x=v>=w and 1 or-1
if w~=v and(r[w+x]-r[w]):Dot(u.Position-r[w])>0 then
w+=x
end
while q()do
if not self.Mover:MoveTo(r[w],q)then
return false
elseif w==v then
return true
end
w+=x
end
return false
end
function d:UseDoor(p,q,r)
local _,_,u=self.Game:Character()
local v,w=nil,k
for _,y in{workspace:FindFirstChild("Dungeons"),workspace:FindFirstChild("TowerGrounds")}do
for _,A in y:GetDescendants()do
if u and A:IsA("ProximityPrompt")and A.Name==p and A.Enabled then
local B=A.Parent
local C=B:IsA("Attachment")and B.WorldPosition or B:IsA("BasePart")and B.Position
local D=C and(C-u.Position).Magnitude
if D and D<w then
v,w=A,D
end
end
end
end
self.Trouble=not v and"the door is not in reach"or nil
if not v or not r()then
return false
end
self.Notice=nil
local x,y=os.clock()+12,0
while r()and not q()and not self.Notice and os.clock()<x do
if os.clock()>=y then
y=os.clock()+l
fireproximityprompt(v)
end
task.wait(0.1)
end
if not q()then
self.Trouble="the server did not respond"
return false
end
task.wait(3)
return true
end
function d:Enter(p)
return self:UseDoor("EnterRootHalls",function()
return self:Inside()
end,p)
end
function d:GoDown(p)
local q=self:Route()
if#q==0 or not self:Walk(q[#q],p)then
return false
end
return self:UseDoor("LeaveRootHalls",function()
return self:InLower()
end,p)
end
function d:GoUp(p)
local q=self:Route()
if#q==0 or not self:Walk(q[1],p)then
return false
end
return self:UseDoor("LeaveRootHalls",function()
return not self:InLower()
end,p)
end
function d:Leave(p)
if self:InLower()and not self:GoUp(p)then
return false
end
local q,r=self:Map(),self:Route()
local s=q and q:FindFirstChild("GateDoor")
if not s or#r==0 or not self:Walk(r[1],p)then
return false
end
return self.Mover:MoveTo(s:GetPivot().Position+Vector3.new(0,0,-14),p)
and self:UseDoor("LeaveRootHalls",function()
return not self:Inside()
end,p)
end
function d:Destroy()
if self.Connection then
self.Connection:Disconnect()
end
end
return d
end
a["Core/Dungeons"]=function()
local d={}
d.__index=d
local e=Vector3.new(1,0,1)
local f=10
local g=20
local h=198
local i=265
local j=100
local k=3
local l=20
local function m(n,...)
for _,p in{...}do
n=n and n:FindFirstChild(p)
end
return n
end
local function n()
return workspace:FindFirstChild("Hades Dungeon")
end
d.Rooms={
{
Id="LastSun",WalkFrom=450,
Min=Vector3.new(-3620,225,-2740),Max=Vector3.new(-3070,420,-1980),
Outer=Vector3.new(-3160,68,-1326),Inner=Vector3.new(-3395,247,-2020),
Enter=function(self,p)
return self:UseDoor(m(workspace,"Last Sun Dungeon","Passage","EntranceDoor","Prompt"),p)
end,
Leave=function(self,p)
return self:UseDoor(m(workspace,"Last Sun Dungeon","Passage","ExitDoor","Prompt"),p)
end,
},
{
Id="Apis",Parent="LastSun",
Min=Vector3.new(-3261,225,-2400),Max=Vector3.new(-3080,420,-2300),
Outer=Vector3.new(-3271.1,246.5,-2351.2),Inner=Vector3.new(-3252,246.5,-2351),
Enter=function(self,p)
return self:PassSunDoor(Vector3.new(-3235,246.5,-2351),p)
end,
Leave=function(self,p)
return self:PassSunDoor(Vector3.new(-3280,246.5,-2351.2),p)
end,
},
{
Id="Hades",WalkFrom=1950,Needs="Cerberus",
Min=Vector3.new(-10520,20,-6100),Max=Vector3.new(-10060,420,-4950),
Outer=Vector3.new(-10292,-273,-3150),Inner=Vector3.new(-10292,203,-4992),
Locked=function()
local o=n()
return o~=nil and o:GetAttribute("GateOpen")~=true and"Sealed by Cerberus"or nil
end,
Enter=function(self,p)
self.Mover:MoveTo(Vector3.new(-10292,-273,-3163),function()
return p()and self:Height()< -j
end)
return self:Settled("Hades",2,p)
end,
Leave=function(self,p)
return self:UseDoor(m(n(),"Passage","ExitDoor","Prompt"),p)
end,
},
{
Id="Crypt",Parent="Hades",
Min=Vector3.new(-10520,20,-6100),Max=Vector3.new(-10060,420,-5354),
Outer=Vector3.new(-10292,203,-5282),Inner=Vector3.new(-10292,203,-5426),
Enter=function(self,p)
return self:RideLift(Vector3.new(-10292,203,-5426),p)
end,
Leave=function(self,p)
return self:RideLift(Vector3.new(-10292,203,-5282),p)
end,
},
{
Id="Throne",Parent="Crypt",
Min=Vector3.new(-10520,20,-6100),Max=Vector3.new(-10060,420,-5682),
Outer=Vector3.new(-10292,203,-5668),Inner=Vector3.new(-10292,203,-5698),
Enter=function(self,p)
return self:OpenHall(p)and self.Mover:MoveTo(Vector3.new(-10292,203,-5702),p)
end,
Leave=function(self,p)
return self:OpenHall(p)and self.Mover:MoveTo(Vector3.new(-10292,203,-5660),p)
end,
},
}
local o={}
for _,q in d.Rooms do
o[q.Id]=q
end
function d.new(p,q)
return setmetatable({Game=p,Mover=q,Trouble=nil,TroubleAt=0},d)
end
function d:RoomAt(q)
local r=nil
for _,t in d.Rooms do
if q:Max(t.Min)==q and q:Min(t.Max)==q then
r=t
end
end
return r
end
function d:Here()
local _,_,s=self.Game:Character()
return s and self:RoomAt(s.Position)
end
function d:Height()
local _,_,s=self.Game:Character()
return s and s.Position.Y or 0
end
function d:Contains(q)
return self:RoomAt(q)~=nil
end
function d:Inside()
return self:Here()~=nil
end
function d:Walks(q)
local _,_,t=self.Game:Character()
if not t then
return false
elseif self:RoomAt(t.Position)then
return true
end
for _,v in(self.Approaching or q)and d.Rooms or{}do
if v.WalkFrom and((t.Position-v.Outer)*e).Magnitude<v.WalkFrom then
return true
end
end
return false
end
local function p(q)
local r={}
while q do
table.insert(r,q)
q=o[q.Parent]
end
return r
end
function d:DungeonAt(r)
local s=p(self:RoomAt(r))
return#s>0 and s[#s].Id or nil
end
function d:Doors(r,s)
local t,u=p(r),p(s)
while#t>0 and t[#t]==u[#u]do
table.remove(t)
table.remove(u)
end
local v={}
for w=#u,1,-1 do
table.insert(v,u[w])
end
return t,v
end
function d:Flatten(r,s)
local t,u=self:Doors(self:RoomAt(r),self:RoomAt(s))
local v=0
for _,x in t do
v+=(x.Inner-r).Magnitude
r=x.Outer
end
for w=#u,1,-1 do
v+=(s-u[w].Inner).Magnitude
s=u[w].Outer
end
return r,s,v
end
function d:Needs(r)
local _,t=self:Doors(self:Here(),self:RoomAt(r))
for _,v in t do
if v.Locked and v.Locked()then
return v.Needs
end
end
return nil
end
function d:Notice()
return os.clock()-self.TroubleAt<l and self.Trouble or nil
end
function d:Fail(r)
self.Trouble,self.TroubleAt=r,os.clock()
return false
end
function d:Connect(r,s,t)
local u=self:RoomAt(r)
for _=1,12 do
if not s()or not self.Game:Character()then
return false
end
local w=self:Here()
if w==u then
return true
end
local x,y=self:Doors(w,u)
local z=x[1]or y[1]
local A=x[1]and z.Inner or z.Outer
local B=w and function(B)
return self.Mover:MoveTo(B,s)
end or t
local C=os.clock()
self.Approaching=not w and z or nil
local D=B(A)
self.Approaching=nil
if not s()then
return false
elseif not D then
return self:Fail(("could not walk to the %s door"):format(z.Id))
elseif not x[1]and z.Locked and z.Locked()then
return self:Fail(z.Locked())
elseif not(x[1]and z.Leave or z.Enter)(self,s)or self:Here()==w then
if s()and self.TroubleAt<C then
self:Fail(("the %s door did not let us through"):format(z.Id))
end
return false
end
end
return false
end
function d:UseDoor(r,s)
local _,_,v=self.Game:Character()
if not r or not v then
return self:Fail("the door has not loaded")
end
local w=v.Position
task.wait(0.7)
if not s()then
return false
end
fireproximityprompt(r)
local x=os.clock()+f
while s()and self.Mover:DistanceTo(w)<j and os.clock()<x do
task.wait(0.1)
end
if self.Mover:DistanceTo(w)<j or not self.Game:Character()then
return self:Fail("the door did not open")
end
task.wait(k)
return true
end
function d:Settled(r,s,t)
local u=os.clock()+s
while t()and self:Here()~=o[r]and os.clock()<u do
task.wait(0.1)
end
if self:Here()~=o[r]then
return false
end
task.wait(k)
return true
end
local function q(r,s,t)
local u=os.clock()+s
while t()and not r()and os.clock()<u do
task.wait(0.05)
end
return r()
end
function d:PassSunDoor(s,t)
local u=m(workspace,"Last Sun Dungeon","LastSunSetup","Apis","SunDoor")
local function v()
local w=u and u.Value
return w~=nil and w.Position.Y>i
end
if not q(v,f,t)then
return self:Fail("the sun door stayed shut")
end
return self.Mover:MoveTo(s,function()
return t()and(v()or self.Mover:DistanceTo(s)<15)
end)
end
function d:RideLift(s,t)
local u=m(n(),"LiftDeck")
if not u or not q(function()
return u.Position.Y>h
end,g,t)then
return self:Fail("the lift did not come up")
end
return self.Mover:MoveTo(s,t)
end
function d:OpenHall(s)
local t=m(n(),"Walls","GreatDoor")
local function u()
return t~=nil and not t.CanCollide
end
if u()then
return true
end
local v=m(n(),"Passage","SecondSeal","Prompt")
local w=v and v.Parent.Position
local x=self:Here()
if not v or x~=o.Crypt then
return self:Fail("the great door is shut")
end
if not self.Mover:MoveTo(Vector3.new(w.X,w.Y-2,w.Z+4),s)then
return self:Fail("could not walk to the second seal")
end
if q(function()return u()or v.Enabled end,f,s)and not u()then
task.wait(0.5)
fireproximityprompt(v)
end
return q(u,f,s)and self.Mover:MoveTo(o.Throne.Outer,s)or self:Fail("the great door is shut")
end
function d:Summary()
local s,t=self:Here(),n()
local u={LastSun="Last Sun Dungeon",Apis="Court of Apis",Hades="Citadel cells",Crypt="Citadel crypt",Throne="Throne Hall"}
return("You are: %s\nHades Citadel: %s"):format(s and u[s.Id]or"outside",
not t and"not loaded"or t:GetAttribute("GateOpen")==true and"open"or"sealed until Cerberus falls")
end
function d:Destroy()end
return d
end
a["Core/Sanctuary"]=function()
local d=game:GetService("ReplicatedStorage")
local e={}
e.__index=e
e.Gate=Vector3.new(720,60,-3492)
e.Folder="Sanctuaries"
e.Summit=4
local f=90
local g=50
local h=94
local i=15
local j=14
local k=Vector3.new(1,0,1)
function e.new(l,m)
local self=setmetatable({Game=l,Mover=m,Notice=nil},e)
local o=d:FindFirstChild("SanctuaryEntry")
if o then
self.Connection=o.OnClientEvent:Connect(function(p,q)
if p=="Chat"and not self:Inside()then
self.Notice=tostring(q)
end
end)
end
return self
end
function e:Contains(m)
return math.abs(m.X)<650 and m.Z< -11350 and m.Z> -12650
end
function e:Inside()
return self.Game.Player:GetAttribute("InSanctuary")~=nil
end
function e:Map()
local m=self.Game.Player:GetAttribute("InSanctuary")
local n=workspace:FindFirstChild(e.Folder)
return m and n and n:FindFirstChild("FrozenSanctuary"..tostring(m))
end
function e:Anchor(m)
local n=self:Map()
local o=n and n:FindFirstChild("Anchors")
local p=o and o:FindFirstChild(m)
return p and p.Position
end
function e:Route()
local m=self:Map()
local n,o=m and m:FindFirstChild("Origin"),m and m:FindFirstChild("Collision")
if self.Cached and self.Cached.Map==m then
return self.Cached
elseif not n or not o or not self:Anchor("Summit")or not self:Anchor("Arrive")then
return nil
end
local p,q=n.Position,{}
for _,s in o:GetChildren()do
if s.Name:find("StairWalk",1,true)and s:IsA("BasePart")then
local t=(s.Position-p)*k
local u=math.round(s.Position.Y*2)
q[u]=Vector3.new(p.X,s.Position.Y+1,p.Z)+t.Unit*f
end
end
local r={}
for _,t in q do
table.insert(r,t)
end
if#r<40 then
return nil
end
table.sort(r,function(s,t)
return s.Y<t.Y
end)
local s=self:Anchor("Arrive")
local t=Vector3.new(p.X,s.Y,p.Z)+((s-p)*k).Unit*h
local u={Map=m,Points={s,t},Landings={}}
local v=1
for w,x in r do
local y=self:Anchor("Landing"..v)
if y and x.Y>=y.Y-0.5 then
table.insert(u.Points,y)
u.Landings[v]=#u.Points
v+=1
elseif w%2==1 or w==#r then
table.insert(u.Points,x)
end
end
table.insert(u.Points,self:Anchor("Summit"))
u.Landings[e.Summit]=#u.Points
u.Barrier=u.Landings[3]
if not u.Barrier then
return nil
end
self.Cached=u
return u
end
function e:Center(m)
return self:Anchor(m==e.Summit and"Boss"or"Platform"..m)
end
function e:PlatformAt(m)
for n=1,e.Summit do
local o=self:Center(n)
local p=n==e.Summit and 75 or g
if o and math.abs(m.Y-o.Y)<i and((m-o)*k).Magnitude<p then
return n
end
end
return nil
end
function e:Sealed()
local m=self:Map()
local n=m and m:FindFirstChild("Collision")
for _,p in n and n:GetChildren()or{}do
if p.Name:find("Collide_Barrier",1,true)and p.CanCollide then
return true
end
end
return false
end
local function l(m,n)
local o,p=1,math.huge
for q,r in m do
local s=(r-n).Magnitude
if s<p then
o,p=q,s
end
end
return o
end
function e:Climb(n,o)
local p=self:Route()
local _,_,s=self.Game:Character()
if not p or not s then
task.wait(1)
return false
elseif n>p.Barrier and self:Sealed()then
return false
end
local t=self:PlatformAt(s.Position)
local u=t and p.Landings[t]or l(p.Points,s.Position)
local v=n>=u and 1 or-1
while o()do
if not self.Mover:MoveTo(p.Points[u],o)then
return false
elseif u==n then
return true
end
u+=v
end
return false
end
function e:GoToPlatform(n,o,p)
local q=self:Route()
local _,_,t=self.Game:Character()
if not q or not t then
task.wait(1)
return false
end
if p or self:PlatformAt(t.Position)~=n then
if not self:Climb(q.Landings[n],o)then
return false
end
end
return p or self.Mover:MoveTo(self:Center(n),o)
end
function e:Approach(n,o)
local p=self:Route()
local _,_,s=self.Game:Character()
if not p or not s then
return false
end
local t=self:PlatformAt(n)
if t then
return self:PlatformAt(s.Position)==t or self:Climb(p.Landings[t],o)
end
return self:Climb(l(p.Points,n),o)
end
function e:UseDoor(n,o,p)
if not n or not p()then
return false
end
task.wait(0.5)
self.Notice=nil
fireproximityprompt(n)
local q=os.clock()+12
while p()and not o()and not self.Notice and os.clock()<q do
task.wait(0.1)
end
if not o()then
return false
end
task.wait(3)
return true
end
function e:Enter(n)
if not self.Mover:MoveTo(e.Gate,n)then
return false
end
local o=workspace.Map:FindFirstChild("Ferry")
return self:UseDoor(o and o:FindFirstChild("EnterSanctuary",true),function()
return self:Inside()
end,n)
end
function e:Leave(n)
local o=self:Route()
local _,_,r=self.Game:Character()
if not o or not r then
task.wait(1)
return false
end
local s=r.Position.Y>self:Center(e.Summit).Y-i
local t=s and"SummitExit"or"PassageExit"
if not self:Climb(s and#o.Points or 1,n)or not self.Mover:MoveTo(self:Anchor(t),n)then
return false
end
return self:UseDoor(self:Map().Anchors[t]:FindFirstChild("LeaveSanctuary"),function()
return not self:Inside()
end,n)
end
function e:Destroy()
if self.Connection then
self.Connection:Disconnect()
end
end
return e
end
a["Combat/Threats"]=function()
local d=game:GetService("RunService")
local e={}
e.__index=e
e.Modes={"Parry + Evade","Parry only","Evade only"}
local f=2.5
local g=0.25
local h=0.9
local i=Vector3.new(1,0,1)
local j=50
local k={Boar=CFrame.Angles(0,-math.pi/2,0)}
function e.new(l,m,n)
local self=setmetatable({},e)
self.Game=l
self.Mover=m
self.Settings=n
self.Enabled=false
self.Lesson=false
self.Active={}
self.Parries,self.Evades=0,0
self.NextParry=0
self.Unhook=l:OnEffect(function(p)
self:OnEffect(p)
end)
self.Connection=d.Heartbeat:Connect(function()
self:Update()
end)
return self
end
function e.Facing(l)
local m=l:FindFirstChild("HumanoidRootPart")
return m and m.CFrame*(k[l:GetAttribute("MobType")]or CFrame.identity)
end
local function l(m,n)
return{
Contains=function(o)
return((o-m())*i).Magnitude<=n+f
end,
Exit=function(o)
local p=(o-m())*i
local q=p.Magnitude>0.1 and p.Unit or Vector3.xAxis
return m()+q*(n+f+2)
end,
}
end
local function m(n,o,p)
return{
Contains=function(q)
local r=n():PointToObjectSpace(q)
return math.abs(r.X)<=o/2+f and math.abs(r.Z)<=p/2+f
end,
Exit=function(q)
local r=n()
local s=r:PointToObjectSpace(q)
local t=(s.X>=0 and 1 or-1)*(o/2+f+2)
return r:PointToWorldSpace(Vector3.new(t,0,s.Z))
end,
}
end
local function n(o,p)
local q={}
for _,s in o do
table.insert(q,l(function()
return s
end,p))
end
local function r(s)
for _,u in q do
if u.Contains(s)then
return u
end
end
return nil
end
return{
Contains=function(s)
return r(s)~=nil
end,
Exit=function(s)
for _=1,4 do
local u=r(s)
if not u then
break
end
s=u.Exit(s)
end
return s
end,
}
end
local function o(p,q)
if p.Request=="AttackRing"then
local r=typeof(p.Offset)=="CFrame"and p.Offset or CFrame.identity
local function s()
if typeof(p.Frame)=="CFrame"then
return p.Frame
end
local t=q.CFrame*r
return typeof(p.Position)=="Vector3"and t.Rotation+p.Position or t
end
local t,u=tonumber(p.BoxWidth),tonumber(p.BoxLength)
if t and u and t>0 and u>0 then
return m(s,t,u)
elseif tonumber(p.Radius)then
return l(function()
return s().Position
end,tonumber(p.Radius))
end
elseif p.Request=="BoarRush"and p.Action=="Windup"then
return m(function()
local r=q.Position
return CFrame.lookAlong(r,q.CFrame.RightVector*i)*CFrame.new(0,0,-p.Length/2)
end,p.Width,p.Length)
elseif p.Request=="DirewolfLeap"and p.Action=="Windup"
or p.Request=="CairnWarden"and p.Action=="CairnTell"then
return l(function()
return p.Position
end,p.Radius)
elseif p.Request=="CairnWarden"and p.Action=="RushTell"then
return m(function()
return p.Frame
end,p.Width,p.Length)
elseif p.Request=="Skaldris"and p.Action=="Icefall"then
return n(p.Spots,p.Radius)
elseif p.Request=="Skaldris"and p.Action=="DiveLine"then
return m(function()
return CFrame.lookAt(p.From,p.To)*CFrame.new(0,0,-(p.To-p.From).Magnitude/2)
end,p.Width or 26,(p.To-p.From).Magnitude)
elseif p.Request=="FireKing"then
if p.Action=="Fireball"then
return l(function()
return p.Position
end,tonumber(p.Radius)or 8)
elseif p.Action=="Gather"then
return l(function()
return q.Position
end,p.NovaRadius)
elseif p.Action=="Lane"then
return m(function()
return CFrame.lookAt(p.From,p.To)*CFrame.new(0,0,-(p.To-p.From).Magnitude/2)
end,tonumber(p.Width)or 13,(p.To-p.From).Magnitude)
elseif p.Action=="Breath"then
local r=tonumber(p.Reach)or 62
return m(function()
return q.CFrame*CFrame.new(0,0,-r/2)
end,j,r)
end
end
return nil
end
function e:ReadFireKing(q)
local r=q.Model
if typeof(r)~="Instance"then
for _,t in workspace.Alive.Mobs:GetChildren()do
if t:GetAttribute("MobType")=="FireKing"then
r=t
end
end
end
local s=table.clone(q)
s.Model=r
if q.Action=="Fireball"then
s.Duration=tonumber(q.Delay)or 1.35
elseif q.Action=="Gather"then
local t=(self.Game:MobData("FireKing")or{}).combat
local u,v=t and t.nova,tonumber(q.Duration)
if not u or not v or math.abs(v-u.hitTime)>0.2 then
return nil
end
s.NovaRadius,s.Lead=u.radius,1.6
elseif q.Action=="Breath"then
s.Linger,s.Duration=tonumber(q.Duration)or 1.1,0
elseif q.Action=="Lane"then
s.Linger=1
else
return nil
end
return s
end
local function p(q)
if q.Request~="AttackRing"or typeof(q.Frame)=="CFrame"or typeof(q.Position)=="Vector3"then
return nil
end
local r=typeof(q.Offset)=="CFrame"and q.Offset.Position or Vector3.zero
local s=tonumber(q.BoxLength)
local t=s and s>0 and s/2 or tonumber(q.Radius)
return t and(r*i).Magnitude+t+f
end
local q={BoarRush=1,RushTell=0.7,DiveLine=1.2}
function e:OnEffect(s)
if not(self.Enabled or self.Lesson)or typeof(s)~="table"or s.Pvp then
return
end
if s.Request=="FireKing"then
s=self:ReadFireKing(s)
if not s then
return
end
end
local t=s.Model
if typeof(t)~="Instance"or not t:IsDescendantOf(workspace.Alive.Mobs)then
return
end
local u=t:FindFirstChild("HumanoidRootPart")
local v=tonumber(s.Duration)or tonumber(s.HitIn)
local w=u and v and o(s,u)
if w then
table.insert(self.Active,{
Mob=t,
Shape=w,
HitAt=(tonumber(s.SentAt)or self.Game:Now())+v,
Unparryable=s.Unparryable==true or s.Request~="AttackRing",
Reach=p(s),
Lead=s.Request=="FireKing"and s.Lead or h,
Linger=s.Request=="FireKing"and s.Linger or q[s.Request]or q[s.Action]or 0.2,
})
end
end
function e:Update()
if#self.Active==0 then
return
end
local s,t,u=self.Game:Character()
local v=self.Game:Now()
for w=#self.Active,1,-1 do
local x=self.Active[w]
local y=x.Mob.Parent and x.Mob:FindFirstChildOfClass("Humanoid")
local z=x.Mob:FindFirstChild("HumanoidRootPart")
if not y or y.Health<=0 or not z or v>x.HitAt+x.Linger then
table.remove(self.Active,w)
elseif s and t and(self.Enabled or self.Lesson)then
local A=x.Shape.Contains(u.Position)
if A or e.InReach(x,u.Position)then
self:React(x,u,v,A)
end
end
end
end
function e.InReach(r,s)
local t=r.Mob:FindFirstChild("HumanoidRootPart")
return r.Reach~=nil and not r.Unparryable and t~=nil
and((t.Position-s)*i).Magnitude<=r.Reach
end
function e:CanParry(s)
if s.Unparryable or self.Settings.Mode=="Evade only"and not self.Lesson then
return false
end
if s.Parried then
return true
end
local t=self.Game.Skills
return os.clock()>=self.NextParry
and t.GetCooldown("Parry")<=math.max(s.HitAt-self.Game:Now()-g,0)
and self.Game:Call(t.CanAfford,"Parry")
end
function e:React(s,t,u,v)
local w=s.HitAt-u
if self:CanParry(s)then
local x=self.Game.Player:GetNetworkPing()
if not s.Parried and w<=g+x then
s.Parried=true
self.NextParry=os.clock()+0.3
self.Parries+=1
task.spawn(function()
self.Game:Call(self.Game.Skills.Cast,"Parry")
end)
end
return
end
if v and self.Settings.Mode~="Parry only"and w<=s.Lead then
if not s.Evaded then
s.Evaded=true
self.Evades+=1
end
self.Mover:EvadeTo(self:SafePoint(s,t.Position),math.max(w,0)+s.Linger)
end
end
function e:SafePoint(s,t)
local u=e.Facing(s.Mob)
local v=(u*CFrame.new(0,0,6)).Position
local w=s.Shape.Contains(v)and s.Shape.Exit(t)or v
local x=self.Mover:GroundY(Vector3.new(w.X,t.Y,w.Z),5)
return Vector3.new(w.X,x or t.Y,w.Z)
end
function e:Imminent(s)
local _,_,v=self.Game:Character()
local w=self.Game:Now()
for _,y in v and self.Active or{}do
if y.HitAt-w<s and y.Mob.Parent
and y.Mob:FindFirstChild("HumanoidRootPart")
and(y.Shape.Contains(v.Position)or e.InReach(y,v.Position))then
return true
end
end
return false
end
function e:SetEnabled(s)
self.Enabled=s
table.clear(self.Active)
end
function e:Destroy()
self.Enabled=false
self.Unhook()
self.Connection:Disconnect()
end
return e
end
a["Combat/Fighter"]=function()
local d=c("Combat/Threats")
local e=c("Core/World")
local f={}
f.__index=f
local g=20
local h=Vector3.new(1,0,1)
local i=145
local j=15
local k=45
local l=5
function f.new(m,n,o,p,q,r)
return setmetatable({Game=m,Data=n,Mover=o,Settings=p,Skills=q,Forms=r,Kills=0,NextEquip=0},f)
end
function f:Reach()
local n=self.Data:EquippedWeaponData()
if n and typeof(n.Projectile)=="table"then
return math.min((n.Projectile.Range or 120)*0.3,35),true
end
local o=n and n.Hitboxes and n.Hitboxes[1]
if o and typeof(o.Size)=="Vector3"and o.Offset then
local p=typeof(o.Offset)=="CFrame"and o.Offset.Position or o.Offset
return o.Size.Z/2-p.Z,false
end
return 6,false
end
function f:EnsureWeapon()
if self.Game:HasState("WeaponEquipped")then
return true
end
if os.clock()>=self.NextEquip then
self.NextEquip=os.clock()+1.5
self.Game:Call(function()
self.Game.Weapon.Equip(self.Game.Stand.IsOut())
end)
end
return false
end
function f:DistanceToBody(n)
if n.Size.Y<=j then
return self.Mover:DistanceTo(n.Position)
end
local _,_,q=self.Game:Character()
return q and self.Mover:DistanceTo(Vector3.new(n.Position.X,q.Position.Y,n.Position.Z))or math.huge
end
function f:AttackCFrame(n,o,p)
local q=d.Facing(n)
local r=n:FindFirstChild("HumanoidRootPart")
if not q or not r then
return nil
end
local s=math.min(r.Size.X,r.Size.Z)/2
local t=q.LookVector*h
t=t.Magnitude>0.05 and t.Unit or Vector3.zAxis
local u=r.Position-t*(s+o*0.6)
local _,_,x=self.Game:Character()
if p and x then
u=p(r,s+o*0.6,x.Position)
end
if not n:GetAttribute("Swimmer")and self.Mover:Crosses(r.Position,Vector3.new(u.X,r.Position.Y,u.Z))then
u=x and r.Position+((x.Position-r.Position)*h).Unit*(s+o*0.6)or u
end
if r.Size.Y>j then
u=Vector3.new(u.X,r.Position.Y-r.Size.Y/2+3,u.Z)
end
local y=not n:GetAttribute("Swimmer")and self.Mover:GroundY(u,l)
u=Vector3.new(u.X,y or r.Size.Y>j and u.Y or r.Position.Y,u.Z)
return CFrame.lookAt(u,Vector3.new(r.Position.X,u.Y,r.Position.Z))
end
function f:HealthRatio()
local _,o=self.Game:Character()
return o and o.Health/o.MaxHealth or 0
end
function f:ResumeRatio()
return math.clamp(math.max(self.Settings.ResumePercent,self.Settings.RetreatPercent+5),0,100)/100
end
function f:NeedsRest()
local n=self:HealthRatio()
if n<=0 then
self.Resting=false
elseif n<self.Settings.RetreatPercent/100 then
self.Resting=true
elseif n>=self:ResumeRatio()-0.005 then
self.Resting=false
end
return self.Resting==true
end
function f:QuietSpot(n)
local _,_,q=self.Game:Character()
if not q then
return nil
end
local r={}
for _,t in workspace.Alive.Mobs:GetChildren()do
local u=e.IsAlive(t)and t.HumanoidRootPart
if u and(u.Position-q.Position).Magnitude<400 then
table.insert(r,u.Position)
end
end
local s,t=nil,-math.huge
for _,v in n and{100,160,230}or{0,60,100,160,230}do
for w=1,v==0 and 1 or 12 do
local x=w*math.pi/6
local y=q.Position+Vector3.new(math.cos(x),0,math.sin(x))*v
local z=self.Mover:GroundY(y)
if v==0 or z and math.abs(z-q.Position.Y)<25 then
local A=i
for _,C in r do
A=math.min(A,((C-y)*h).Magnitude)
end
local B=A-v*0.05
if B>t then
s,t=y,B
end
end
end
end
return s
end
function f:Recover(n)
local o=self:QuietSpot()
while o and n()and self:NeedsRest()do
self.Mover:MoveTo(o,n)
o=nil
local p=self:HealthRatio()
while n()and self:NeedsRest()do
task.wait(0.25)
self.Skills:HealIfReady()
local q=self:HealthRatio()
if q<p-0.01 then
o=self:QuietSpot(true)or self:QuietSpot()
break
end
p=q
end
end
end
local function m(n,o,p)
local q=(p-n.Position)*h
return n.Position+(q.Magnitude>0.1 and q.Unit or Vector3.xAxis)*o
end
function f:Kill(o,p,q)
local r,s=self:Reach()
local t=self.Data:Value("","Equipment","WeaponId")
local u=o:FindFirstChildOfClass("Humanoid")
local v,w=u.Health,os.clock()
local x=self.Game.Player:GetAttribute("AutoAimMode")
if s then
self.Game.Player:SetAttribute("AutoAimMode","Always")
end
self.Mover:Follow(function()
return self:AttackCFrame(o,r,q or self.Mover:Navigates()and m)
end)
self.Mover.Target=function()
local y=o:FindFirstChild("HumanoidRootPart")
return y and y.Position
end
local y="Stopped"
while p()do
if not self.Game:Character()then
y="Died"
break
elseif u.Health<=0 then
y="Killed"
self.Kills+=1
break
elseif not e.IsAlive(o)then
y="Lost"
break
elseif self:HealthRatio()<self.Settings.RetreatPercent/100 then
y="Hurt"
break
elseif self.Data:Value("","Equipment","WeaponId")~=t then
y="Swapped"
break
end
local z=o.HumanoidRootPart
local A=self:DistanceToBody(z)<=r+math.max(z.Size.X,z.Size.Z)/2+1
if u.Health<v or self.Mover.Breathing or self.Mover.Yielding or not A and self.Mover:DistanceTo(z.Position)>40 then
v,w=math.min(v,u.Health),os.clock()
elseif os.clock()-w>g then
y="Stuck"
break
end
local B=self.Mover:Navigates()
local C=not self.Mover.Rider:Busy()and(not B or self:DistanceToBody(z)<=k)
if C and self:EnsureWeapon()and A and self.Mover:CanStrike(z.Position)and(B or not self.Mover.Evade)and not self.Mover.Breathing then
self.Forms:Fighting(o)
if not self.Skills:Update(u.Health)then
self.Game:Call(self.Game.Weapon.Use)
end
end
task.wait()
end
if y=="Stopped"and u.Health<=0 then
y="Killed"
self.Kills+=1
end
self.Mover:Stop()
if s then
self.Game.Player:SetAttribute("AutoAimMode",x)
end
return y
end
return f
end
a["Combat/SkillUser"]=function()
local d={}
d.__index=d
d.Styles={"Basic attacks only","Basic attacks + skills"}
local e=0.7
local f=0.7
local g=0.8
local h=1.2
local i=2
local j={
Parry=true,Invisible=true,MountConjuration=true,KiLock=true,
KiSense=true,ShadowStep=true,FeatherStep=true,
}
local k={
ShadowExchange=true,ImpureAlliance=true,MirageStep=true,
UltraInstinct=true,Apocalypse=true,
}
function d.new(l,m,n,o)
return setmetatable({
Game=l,
Data=m,
Threats=n,
Settings=o,
Casts=0,
NextCast=0,
RetryAt={},
Fails={},
},d)
end
function d:Enabled()
return self.Settings.AttackStyle==d.Styles[2]
end
local function l(m)
return m.Heal~=nil and not(m.Damage or m.DamageMultiplier)
end
function d.IsPower(m)
return m.Tree=="Race"or m.Lineage~=nil
end
local function m(n)
return n.UntilAttribute~=nil
end
function d:IsSuitable(o,p)
if not p or p.Kind~="Active"or j[o]or p.Toggle or p.ClientOnly then
return false
elseif p.Held and not p.Lasting then
return false
elseif p.Tree=="Movement"or p.Tree=="Ki"and not p.Heal and not p.Lineage then
return false
end
return true
end
function d:Options(o)
local p,q={},{}
for _,s in{"GetOwned","GetUnusable"}do
for _,u in self.Game:Call(self.Game.Skills[s])do
local v=self.Game:Call(self.Game.SkillData.Get,u)
if not q[u]and self:IsSuitable(u,v)and d.IsPower(v)==(o==true)then
q[u]=true
table.insert(p,{
Value=u,
Text=v.Name..(s=="GetUnusable"and"  (needs another weapon)"or""),
Detail=("Cooldown %ss | Stamina %d%%%s"):format(tostring(v.Cooldown or 0),
math.round((v.StaminaFree and 0 or v.Stamina or 0)*100),l(v)and" | Heal"or""),
})
end
end
end
table.sort(p,function(r,s)
return r.Text<s.Text
end)
return p
end
function d:IsAllowed(o,p)
local q=d.IsPower(p)
if q and not self.Settings.UsePowers then
return false
end
local r=q and self.Settings.Powers or self.Settings.Skills
if#r==0 then
return not k[o]
end
return table.find(r,o)~=nil
end
function d:LeavesReserve(o,p)
if p.StaminaFree then
return true
end
local q=o:GetAttribute("MaxStamina")or 100
local r=(o:GetAttribute("Stamina")or q)/math.max(q,1)
local s=self.Game:Call(function()
return self.Game.SkillData.CostShare(p.Stamina)*self.Game.SkillData.StaminaScale(o)
end)
return r-s>=self.Settings.StaminaReserve/100
end
function d:Next(o)
local p,q=self.Game:Character()
if not p then
return nil
end
local r=q.Health<q.MaxHealth*e
local s,t=nil,-1
for _,v in self.Game:Call(self.Game.Skills.GetOwned)do
local w=self.Game:Call(self.Game.SkillData.Get,v)
if self:IsSuitable(v,w)and self:IsAllowed(v,w)and(self.RetryAt[v]or 0)<=os.clock()then
local x=l(w)or m(w)
local y=x and r or not x and not o
local z=w.Lasting and p:GetAttribute("LastingSkill")==v
local A=x and math.huge or w.Cooldown or 0
if y and not z and A>t
and self.Game:Call(self.Game.Skills.GetCooldown,v)<=0
and self.Game:Call(self.Game.Skills.CanAfford,v)
and not self.Game:Call(self.Game.SkillData.LockedByForm,p,v)
and(x or self:LeavesReserve(p,w))then
s,t=v,A
end
end
end
return s
end
function d:Cast(o)
self.NextCast=os.clock()+f
task.spawn(function()
pcall(self.Game.Call,self.Game,self.Game.Skills.Cast,o)
task.wait(1)
local p=self.Game:Character()
local q=self.Game:Call(self.Game.Skills.GetCooldown,o)>0
or p and p:GetAttribute("LastingSkill")==o
if q then
self.Casts+=1
self.Fails[o]=nil
else
self.Fails[o]=math.min((self.Fails[o]or 0)+1,4)
end
end)
self.RetryAt[o]=os.clock()+2*2^(self.Fails[o]or 0)
end
function d:Update(o)
if not self:Enabled()or os.clock()<self.NextCast or self.Threats:Imminent(g)then
self.WaitingSince=nil
return false
end
local p=self:Next(o<=self:SwingDamage()*i)
if not p then
self.WaitingSince=nil
self.NextCast=os.clock()+0.15
return false
end
if self.Game:HasState("Unable")or self.Game:Call(self.Game.Weapon.SwingActive)then
self.WaitingSince=self.WaitingSince or os.clock()
if os.clock()-self.WaitingSince<h then
return true
end
end
self.WaitingSince=nil
self:Cast(p)
return true
end
function d:HealIfReady()
if self:Enabled()and os.clock()>=self.NextCast and not self.Game:HasState("Unable")then
local o=self:Next(true)
if o then
self:Cast(o)
else
self.NextCast=os.clock()+0.5
end
end
end
function d:SwingDamage()
if os.clock()>=(self.SwingAt or 0)then
self.SwingAt=os.clock()+5
self.Swing=0
for _,p in self.Data:Weapons()do
if p.Equipped then
self.Swing=p.Damage
end
end
end
return self.Swing
end
return d
end
a["Combat/FormUser"]=function()
local d={}
d.__index=d
d.When={"In battle only","Bosses only","Whenever ready"}
local e=0.25
local f=6
local g=3
local h=0.25
local i=1.5
local j=0.4
local function k(l,m)
return l.Blessing~=nil or m>0
end
function d.new(l,m,n,o)
return setmetatable({
Game=l,
Data=m,
Settings=n,
Skills=o,
Activations=0,
Mine={},
RetryAt={},
Fails={},
FoughtAt= -math.huge,
BossAt= -math.huge,
},d)
end
function d.IsForm(l)
return l~=nil and l.Kind=="Active"and l.Toggle==true and l.ToggleAttribute~=nil
and l.ToggleAttribute~="StandSummoned"
end
function d.KindOf(l)
if l.Form and l.Form.Duration then
return"Timed"
elseif l.MeterTime and l.MeterMax then
return"Gauge"
end
return"Drain"
end
function d:OffCost(m)
local n=m.OffCost or 0
if n>0 and self.Game:Call(self.Game.Skills.Has,"ImSpecial")then
local o=self.Game:Call(self.Game.SkillData.Get,"ImSpecial")
n*=o and o.OffCostScale or 1
end
return n
end
function d:Owned()
local m={}
for _,o in self.Game:Call(self.Game.Skills.GetOwned)do
local p=self.Game:Call(self.Game.SkillData.Get,o)
if d.IsForm(p)then
m[o]=p
end
end
return m
end
function d:IsAllowed(m,n)
local o=self.Settings.Powers
if#o==0 then
return not k(n,self:OffCost(n))
end
return table.find(o,m)~=nil
end
function d:Options()
local m={}
for n,o in self:Owned()do
local p=d.KindOf(o)
local q=p=="Gauge"and"Gauge"or p=="Timed"and("Lasts %ds"):format(o.Form.Duration)or"Drains stamina"
if self:OffCost(o)>0 then
q..=(" | Turning it off costs %d%% HP"):format(math.round(self:OffCost(o)*100))
end
table.insert(m,{
Value=n,
Text=o.Name..(k(o,self:OffCost(o))and"  (only if selected)"or""),
Detail=q,
})
end
return m
end
function d:Gauge(m,n)
if d.KindOf(n)=="Gauge"then
local o=self.Game.Player:GetAttribute(n.MeterMax)
local p=self.Game.Player:GetAttribute(n.MeterTime)
if typeof(o)~="number"or o<=0 or typeof(p)~="number"then
return 1,math.huge,math.huge
end
return math.clamp(p/o,0,1),p,o
end
local o=math.max(m:GetAttribute("MaxStamina")or 100,1)
local p=m:GetAttribute("Stamina")or o
return math.clamp(p/o,0,1),p,o
end
function d:Fighting(m)
self.FoughtAt=os.clock()
local n=self.Game:MobData(m:GetAttribute("MobType")or"")
if n and n.boss then
self.BossAt=self.FoughtAt
end
end
function d:Wanted()
if not self.Settings.UsePowers or not self.Skills:Enabled()then
return false
elseif self.Settings.FormWhen==d.When[3]then
return true
end
local m=self.Settings.FormWhen==d.When[2]and self.BossAt or self.FoughtAt
return os.clock()-m<f
end
function d:CanStart(m,n)
local o,p=self:Gauge(m,n)
local q=d.KindOf(n)
if q=="Timed"then
return o>=math.max(n.Form.MinStamina or 0,(n.Form.Cost or 0)+self.Settings.StaminaReserve/100)
elseif q=="Gauge"then
return o>=self.Settings.GaugePercent/100 and p>=math.max(n.MeterMin or 0,n.MinTime or 0)
end
local r=math.max(self.Settings.GaugePercent/100,self.Settings.StaminaReserve/100+h,
n.MinStamina or n.Form and n.Form.MinStamina or 0)
return o>=math.min(r,0.95)
end
function d:ShouldStop(m,n,o,p)
local q=d.KindOf(o)
if q=="Timed"then
return false
end
local r,s=self:Gauge(m,o)
local t=not p
or q=="Gauge"and o.Burnout~=nil and s<=i
or q=="Drain"and r<=self.Settings.StaminaReserve/100
return t and n.Health/math.max(n.MaxHealth,1)>=self:OffCost(o)+(self:OffCost(o)>0 and j or 0)
end
function d:Conflicts(m,n)
local o=n=="SpineImplant"and"HeavenlyRestriction"or n=="HeavenlyRestriction"and"SpineImplant"
return o and m:GetAttribute(o)==true
or self.Game:Call(self.Game.SkillData.LockedByForm,m,n)==true
end
function d:Switch(m,n,o)
self.RetryAt[m]=os.clock()+g*2^(self.Fails[m]or 0)
pcall(self.Game.Call,self.Game,self.Game.Skills.Cast,m)
local p=os.clock()+1.5
repeat
task.wait(0.1)
local q=self.Game:Character()
if q and(q:GetAttribute(n.ToggleAttribute)==true)==o then
self.Fails[m]=nil
self.Mine[m]=o or nil
if o then
self.Activations+=1
end
return
end
until os.clock()>p
self.Fails[m]=math.min((self.Fails[m]or 0)+1,4)
end
function d:Tick()
local m,n=self.Game:Character()
if not m then
table.clear(self.Mine)
return
end
local o=self:Wanted()
if not o and next(self.Mine)==nil then
return
end
for p,q in self:Owned()do
local r=m:GetAttribute(q.ToggleAttribute)==true
if not r then
self.Mine[p]=nil
end
local s=os.clock()>=(self.RetryAt[p]or 0)and self.Game:Call(self.Game.Skills.GetCooldown,p)<=0
if s and r and self.Mine[p]and self:ShouldStop(m,n,q,o and self:IsAllowed(p,q))then
self:Switch(p,q,false)
elseif s and not r and o and self:IsAllowed(p,q)and not self:Conflicts(m,p)
and self:CanStart(m,q)and not self.Game:HasState("Stunned")then
self:Switch(p,q,true)
end
end
end
function d:Start()
self.Running=true
task.spawn(function()
while self.Running do
local m,n=pcall(self.Tick,self)
if not m and n~=self.LastError then
self.LastError=n
warn("[Ascendia] forms:",n)
end
task.wait(e)
end
end)
end
function d:Destroy()
self.Running=false
end
function d:Summary()
local m=self.Game:Character()
if not m then
return"Waiting for the character"
end
local n={}
for o,p in self:Owned()do
local q=self:Gauge(m,p)
local r=self.Game:Call(self.Game.Skills.GetCooldown,o)
local s=d.KindOf(p)
local t=m:GetAttribute(p.ToggleAttribute)==true and"ON"
or not self:IsAllowed(o,p)and"not selected"
or r>0 and("ready in %ds"):format(math.ceil(r))or"off"
table.insert(n,("%s: %s%s"):format(p.Name,t,
s=="Gauge"and(" | gauge %d%%"):format(math.round(q*100))or""))
end
table.sort(n)
return#n>0 and table.concat(n,"\n")or"No race or lineage form learned"
end
return d
end
a["Combat/Loot"]=function()
local d={}
d.__index=d
local e=7
local f=30
local g=4
function d.new(h,i,j)
local self=setmetatable({Game=h,Mover=i,Travel=j,Drops={},Fails=setmetatable({},{__mode="k"}),Skip=setmetatable({},{__mode="k"})},d)
self.Unhook=h:OnEffect(function(l)
if typeof(l)~="table"then
return
end
if l.Request=="ItemDrop"and l.OwnerId==h.Player.UserId and typeof(l.Land)=="Vector3"then
self.Drops[l.Id]={
Position=l.Land,
ReadyAt=os.clock()+(l.FlightTime or 0.5),
ExpiresAt=os.clock()+(l.UnclaimedTime or 30),
}
elseif l.Request=="ItemClaim"or l.Request=="ItemExpire"then
if l.Id then
self.Drops[l.Id]=nil
end
end
end)
return self
end
function d:CollectDrops(i)
task.wait(0.3)
for j,k in table.clone(self.Drops)do
if not i()then
return
end
if os.clock()<k.ExpiresAt and self.Drops[j]and self.Mover:DistanceTo(k.Position)<80 then
self.Mover:MoveTo(k.Position,i)
local l=math.max(os.clock(),k.ReadyAt)+0.8
while i()and self.Drops[j]and os.clock()<l do
task.wait()
end
end
self.Drops[j]=nil
end
end
function d:Chests()
local i={}
local j=workspace:FindFirstChild("QuestChests")
for _,l in j and j:GetChildren()or{}do
if l:GetAttribute("ChestId")
and l:GetAttribute("OwnerUserId")==self.Game.Player.UserId
and not l:GetAttribute("OpenedAt")
and(self.Skip[l]or 0)<os.clock()then
table.insert(i,l)
end
end
return i
end
function d:HasChest()
return#self:Chests()>0
end
function d:OpenChests(i)
for _,k in self:Chests()do
local l=k:GetPivot().Position
local function m()
return i()and self.Game:Character()and k.Parent and not k:GetAttribute("OpenedAt")
end
local n=m()and self.Travel:GoTo(l,5,i,g)
local o="could not get close"
if n or self.Mover:DistanceTo(l)<=e then
local p=os.clock()+f
while m()and os.clock()<p do
local q=self.Game:Request("QuestChest",{Id=k:GetAttribute("ChestId")})
o=q.message
task.wait(q.ok and 0.4 or 0.8)
end
end
if m()then
self.Fails[k]=(self.Fails[k]or 0)+1
self.Skip[k]=os.clock()+5*3^math.min(self.Fails[k],3)
warn("[Ascendia] chest not opened:",k:GetAttribute("QuestName"),o)
end
end
end
function d:Destroy()
self.Unhook()
end
return d
end
a["Quest/Visitor"]=function()
local d=game:GetService("ReplicatedStorage")
local e=game:GetService("RunService")
local f={}
f.__index=f
local g=7
local h=4
local i=6
local j=22
local k=90
local l=5
local m=180
local n="AscendiaQuestLook"
local o=7
function f.new(p)
return setmetatable({App=p,RetryAt={}},f)
end
function f:Ready(q)
return(self.RetryAt[q]or 0)<=os.clock()
end
function f:Postpone(q)
self.RetryAt[q]=os.clock()+m
end
function f:IsActive(q)
return self.App.Data:ActiveQuests()[q]~=nil
end
local function p(q,r,s)
local t=os.clock()+r
while s()and not q()and os.clock()<t do
task.wait(0.1)
end
return q()
end
function f:PressNext()
local r=self.App.Game.Player.PlayerGui:FindFirstChild("DaveDialogue")
local s=r and r.Enabled and r:FindFirstChild("Box")
local t=s and s:FindFirstChild("Choices")
local u=t and t:FindFirstChild("Next")
if u and u.Visible and firesignal and os.clock()>=(self.NextPressAt or 0)then
self.NextPressAt=os.clock()+0.8
firesignal(u.Activated)
end
end
function f:WaitScene(r)
local s=self.App.Game.Cinematic
return p(function()
self:PressNext()
return not self.App.Game:Call(s.Playing)
end,k,r)
end
function f:LookAt(r,s,t,u)
e:BindToRenderStep(n,Enum.RenderPriority.Camera.Value+1,function()
local _,_,x=self.App.Game:Character()
if x and not self.App.Game:Call(self.App.Game.Cinematic.Playing)then
local y=(x.Position-r)*Vector3.new(1,0,1)
y=y.Magnitude>0.5 and y.Unit or Vector3.xAxis
workspace.CurrentCamera.CFrame=CFrame.lookAt(x.Position+y*8+Vector3.new(0,4,0),r)
end
end)
local v,w=pcall(p,s,t,u)
e:UnbindFromRenderStep(n)
return v and w
end
function f:NearestPrompt(r)
local s,t=nil,j
for _,v in workspace:GetDescendants()do
local w=v:IsA("ProximityPrompt")and v.Enabled and v.Parent
if w and w:IsA("BasePart")and(w.Position-r).Magnitude<t then
s,t=v,(w.Position-r).Magnitude
end
end
return s
end
function f.Spot(q)
local r=q.Objective
local s=r.Area and d.QuestAreas:FindFirstChild(r.Area)
local t=s and s:FindFirstChildOfClass("Vector3Value")
return t and t.Value or r.Spot
end
function f:Complete(r,s,t)
local u,v=self.App,f.Spot(s)
local function w()
return not self:IsActive(r)
end
if not self:WaitScene(t)then
return false
end
if u.Travel:GoTo(v,g,t,h)then
local x=self:LookAt(v,w,i,t)
local y=not x and t()and self:NearestPrompt(v)
if y then
fireproximityprompt(y)
p(w,i,t)
end
self:WaitScene(t)
if p(w,l,t)then
task.wait(1)
end
end
if not w()and t()then
self:Postpone(r)
end
return w()
end
function f:DaveWaiting()
return self:Ready("DaveTalk")
and self.App.Data:Value(nil,"Dave","State")==""
and self.App.Data:Level()>=o
and not self:IsActive("FindLazyDave")
and workspace:FindFirstChild("LazyDave")~=nil
end
function f:TalkToDave(r)
local s=self.App
local t=workspace.LazyDave:GetPivot().Position
self:WaitScene(r)
if not s.Travel:GoTo(t,g,r)then
return
end
local u=s.Game:Request("Dave",{Action="Talk"})
if u.ok then
u=s.Game:Request("Dave",{Action="Choose",Choice="Yeah"})
s.Game:Request("Dave",{Action="End"})
end
if not p(function()
return s.Data:Value("","Dave","State")~=""
end,3,r)then
self:Postpone("DaveTalk")
end
end
return f
end
a["Quest/Oasis"]=function()
local d=game:GetService("ReplicatedStorage")
local e={}
e.__index=e
local f=6
local g=4
local h=1800
local i=5
local j={"OasisGivers","Townsfolk"}
local k={Vector3.new(910,4,560),Vector3.new(740,4,300),Vector3.new(40,4,290),Vector3.new(-120,4,330)}
function e.new(l)
local self=setmetatable({App=l,Known={},State={},StateAt= -math.huge,Waypoint=1,ByName={}},e)
self.Available=workspace:GetAttribute("Floor")==3
for n,o in l.Game.Quests.Definitions do
if o.Floor==3 then
self.ByName[o.Name]=n
end
end
return self
end
function e:Invoke(...)
local m=d:FindFirstChild("OasisQuests")
local n=m and m:FindFirstChild("Talk")
if not n then
return{ok=false,message="Oasis quests are not available"}
end
local o,p=pcall(n.InvokeServer,n,...)
return o and typeof(p)=="table"and p or{ok=false,message="Server did not respond"}
end
function e:Refresh()
if os.clock()-self.StateAt>i then
self.StateAt=os.clock()
local m=self:Invoke("State")
if m.ok and typeof(m.givers)=="table"then
self.State=m.givers
end
end
return self.State
end
function e:Willing(m)
local n=self:Refresh()[m]
return n~=nil and n.ok==true
end
function e:Model(m)
for _,o in j do
local p=workspace:FindFirstChild(o)
for _,r in p and p:GetChildren()or{}do
if r:GetAttribute("OasisGiver")==m and r:FindFirstChild("HumanoidRootPart")then
return r
end
end
end
return nil
end
function e:IsKnown(m)
local n=self.Known[m]
return n~=nil and os.clock()-n.At<h
end
function e:Offers()
local m={}
for n,o in self.Available and self.Known or{}do
if o.Quest and self:IsKnown(n)and self:Willing(n)then
local p=self:Model(n)
table.insert(m,{Giver=n,Quest=o.Quest,Position=p and p.HumanoidRootPart.Position or o.Position})
end
end
return m
end
function e:Talk(m,n)
local o
for _=1,g do
local q=self:Model(m)
if not n()then
return nil
elseif not q then
local r=self.Known[m]
if not r or not self.App.Travel:GoTo(r.Position,f,n)then
return nil
end
q=self:Model(m)
end
if q and self.App.Travel:GoTo(q.HumanoidRootPart.Position,f,n)then
task.wait(0.3)
o=self:Invoke("Open",m)
if o.ok or not tostring(o.message):find("Too far")then
return o,q
end
end
task.wait(0.3)
end
return o
end
function e:AskNext(m)
if not self.Available then
return false
end
local n,o,p=nil,math.huge,false
for q,r in self:Refresh()do
if r.ok and not self:IsKnown(q)then
p=true
local s=self:Model(q)
local t=s and self.App.Mover:DistanceTo(s.HumanoidRootPart.Position)or math.huge
if t<o then
n,o=q,t
end
end
end
if not n then
local q=p and k[self.Waypoint]
if not q then
self.Waypoint=1
for r in p and self.State or{}do
if not self:IsKnown(r)then
self.Known[r]={At=os.clock()}
end
end
return false
end
if self.App.Travel:GoTo(q,0,m)then
self.Waypoint+=1
task.wait(1)
end
return true
end
local q,r=self:Talk(n,m)
if q and q.ok then
self:Invoke("Leave",n)
self.Known[n]={Quest=self.ByName[q.quest],Position=r.HumanoidRootPart.Position,At=os.clock()}
elseif m()then
self.Known[n]={At=os.clock()}
end
return true
end
function e:Accept(m,n)
local o=self:Talk(m,n)
if o and o.ok then
o=self:Invoke("Accept",m)
end
self.StateAt= -math.huge
return o or{ok=false,message="Could not reach the quest giver"}
end
function e:Progress()
local m,n=0,0
for o in self.State do
n+=1
m+=self:IsKnown(o)and 1 or 0
end
return m,n
end
return e
end
a["Quest/Planner"]=function()
local d={}
local e=6
function d.First(f)
if#f<=1 then
return f[1]
elseif#f>e then
local g=f[1]
for _,i in f do
g=i.Distance<g.Distance and i or g
end
return g
end
local g,h=nil,math.huge
local i={}
local function j(k,l,m,n)
if n>=h then
return
elseif m==#f then
g,h=k,n
return
end
for o,p in f do
if not i[o]then
i[o]=true
j(k or p,p,m+1,n+(l and(p.Position-l.Position).Magnitude or p.Distance))
i[o]=nil
end
end
end
j(nil,nil,0,0)
return g
end
function d.Bundle(f,g,h)
local i,j=table.clone(f),{}
while#j<g and#i>0 do
local k,l=1,-math.huge
for m,n in i do
if n.Rank~=i[1].Rank then
break
end
local o=n.Value
for _,q in j do
if n.Area and q.Area then
o=math.max(o,n.Gain/(n.Work+h((n.Area-q.Area).Magnitude)))
end
end
if o>l then
k,l=m,o
end
end
table.insert(j,table.remove(i,k))
end
return j
end
return d
end
a["Features/AutoQuest"]=function()
local d=c("Features/Feature")
local e=c("Quest/Visitor")
local f=c("Quest/Oasis")
local g=c("Quest/Planner")
local h=d.extend("Auto Quest",1)
h.Tiers={"F","C","B","A","S"}
h.Goals={"Balanced","XP","Marks"}
h.Movements={"Tween","Sprint"}
local i=24
local j=8
local k,l=1,5
local m=45
local n=4
function h.new(o,p)
local self=d.init(h,o,p)
self.Refused={}
self.Uncancellable={}
self.Visitor=e.new(o)
self.Oasis=f.new(o)
return self
end
function h.TierLabel(o,p)
return("%s (%s)"):format(p,o.Game.Quests.Tiers[p].Rarity)
end
function h:LevelLimit()
return self.App.Data:Level()+self.Settings.LevelTolerance
end
function h:Check(p)
local q=p and p.Objective or{}
if q.Kind=="Visit"and q.Spot then
return true
elseif q.Kind~="Defeat"or not q.Mob then
return false,"must be done manually"
elseif not self.App.World:CanReach(q.Mob)then
return false,"location out of reach or behind a closed gate"
end
return true
end
function h:Value(p,q,r)
local s=self.App
local t=s.Game:Call(s.Game.Quests.RewardFor,p,nil,s.Data:Level())
local u=(t.Marks[1]+t.Marks[2])/2
local v=t.Experience+u
if self.Settings.Goal=="XP"then
v=t.Experience
elseif self.Settings.Goal=="Marks"then
v=u
end
local w=s.Game:MobData(q.Objective.Mob)
local x=(w and w.health or 50)/s.Data:Dps()+n
local y,z=s.World:AreaDistance(q.Objective.Mob,r)
local A=s.Travel:Seconds(r)+s.Mover:Seconds(y or 0)
local B=(q.Objective.Count or 1)*x
return v/(B+A),v,B,z
end
function h:IsTaken(p,q)
local r=self.App.Data:Value(nil,"Quests","Taken",p)
return r==q or self.Refused[p..q]==true
end
function h:Candidates()
local p=self.App
local q,r=p.Game.Quests,p.Game:Now()
local s={}
local function t(u,v,w,x,y)
local z=q.Definitions[u]
if not table.find(self.Settings.Tiers,z.Tier)
or z.Objective.Kind~="Defeat"
or(z.LevelRequirement or 1)>self:LevelLimit()
or self:IsTaken(u,x)
or not self:Check(z)then
return
end
local A,B,C,D=self:Value(u,z,w)
if not s[u]or A>s[u].Value then
s[u]={
Id=u,
Name=z.Name,
Rank=table.find(h.Tiers,z.Tier),
Value=A,
Gain=B,
Work=C,
Area=D,
Board=v,
Position=w,
Window=x,
Giver=y,
}
end
end
for u,v in p.Places:Boards()do
local w,x=q.Window(r),q.MinibossHour(r)
for _,z in q.Offers(w,u)do
t(z,u,v,w)
end
if self.Settings.Minibosses then
for _,z in q.MinibossOffers(x,u)do
t(z,u,v,x)
end
end
end
for _,v in self.Oasis:Offers()do
if self.Settings.Minibosses or not q.Definitions[v.Quest].Miniboss then
t(v.Quest,nil,v.Position,"Oasis"..q.Window(r),v.Giver)
end
end
local u={}
for _,w in s do
table.insert(u,w)
end
table.sort(u,function(v,w)
if v.Rank~=w.Rank then
return v.Rank>w.Rank
end
return v.Value>w.Value
end)
return u
end
function h:Step(p)
self.Phase=nil
if#self.Settings.Tiers==0 then
self:SetStatus("Select at least one rarity")
return 1
end
if not self:TakeBody(p)then
return
end
if not self.App.Game:Character()then
self:SetStatus("Waiting for respawn...")
return 1
end
p=self:UntilChest(p)
local q=self:Plan()
if q.Visit or next(q.Mobs)then
return self:Work(p)
elseif self.Visitor:DaveWaiting()then
self:SetStatus("Talking to Lazy Dave")
self.Visitor:TalkToDave(p)
return 0.5
elseif self:CancelNext(q.Blocked)then
return 0.5
end
return self:TakeBatch(p,q)
end
function h:Plan()
local p=self.App
local q={Visit=nil,Visits={},Mobs={},Labels={},Blocked={},Slots=0}
local r=math.huge
for s,t in p.Data:ActiveQuests()do
local u=p.Game.Quests.Definitions[s]
local v,w=self:Check(u)
if not(u and u.Outside)then
q.Slots+=1
end
if v and u.Objective.Kind=="Visit"then
local x=p.Mover:DistanceTo(e.Spot(u))
if self.Visitor:Ready(s)then
local y={Id=s,Definition=u,Position=e.Spot(u),Distance=x}
table.insert(q.Visits,y)
if x<r then
q.Visit,r=y,x
end
end
elseif v then
q.Mobs[u.Objective.Mob]=true
table.insert(q.Labels,("%s %s/%d"):format(u.Name,tostring(t),u.Objective.Count or 1))
else
table.insert(q.Blocked,{
Id=s,
Name=u and u.Name or s,
Reason=w,
CanCancel=u~=nil and not u.Outside,
})
end
end
return q
end
function h:VisitNow(p)
if not self.App.Mover:Navigates()or not p.Visit then
return p.Visit
end
local q,r=self.App.World,table.clone(p.Visits)
for s in p.Mobs do
local t=q:Areas(s)[1]
if t then
table.insert(r,{Position=t,Distance=q:Distance(t),Mob=s})
end
end
local s=g.First(r)
return not s.Mob and s or nil
end
function h:State()
local p=self.App
if not self.Enabled or p.Body.Holder~=self then
return"Idle"
elseif p.Mover.Yielding then
return"Cancelled (you are moving)"
elseif not p.Game:Character()or p.Fighter.Resting or p.Mover.Hop then
return"Recover"
elseif p.Loot:HasChest()then
return"TurnIn"
end
local q=p.Mover.Target and p.Mover.Target()
if q and p.Mover:DistanceTo(q)<=m then
return"Combat"
elseif p.Mover.Navigator.Stuck>0 then
return"Recover"
elseif q then
return"Travel"
elseif p.Mover.Goal then
return"Travel"
end
return self.Phase or"SelectObjective"
end
function h:Progress()
local p={}
for q,r in self.App.Data:ActiveQuests()do
table.insert(p,q.."="..tostring(r))
end
table.sort(p)
return table.concat(p,";")
end
function h:Fight(p,q,r,s)
local t=self:Progress()
local u=d.Fight(self,p,q,r,s)
if u=="Killed"and self.App.Mover:Navigates()then
self.Phase="Verify"
local v=os.clock()+k
while r()and self:Progress()==t and os.clock()<v do
task.wait(0.1)
end
self.Uncounted=self:Progress()==t and(self.Uncounted or 0)+1 or 0
if self.Uncounted==l then
warn("[Ascendia] the server did not count the last",l,"kills:",q)
end
self.Phase=nil
end
return u
end
function h:TakeBatch(p,q)
local r=self.App
local s=math.clamp(self.Settings.MaxQuests,1,r.Game.Quests.MaxActive)-q.Slots
if s<=0 then
local t=q.Blocked[1]
self:SetStatus("Quest slots full. %s: %s",t.Name,t.Reason)
return 3
end
if self.Oasis.Available then
local t,u=self.Oasis:Progress()
local v=t>=j and#self:Candidates()>=s
if not v and self.Oasis:AskNext(function()
self:SetStatus("Asking around the Oasis for quests (%d/%d)",t,u)
return p()and not self:MustYield()
end)then
return 0
end
end
local t=self:Candidates()
if#t==0 then
self:SetStatus("No matching quest. New board in %ds",r.Game.Quests.SecondsLeft(r.Game:Now()))
return 5
end
local u=r.Mover:Navigates()and g.Bundle(t,s,function(u)
return r.Mover:Seconds(u)
end)or table.move(t,1,math.min(s,#t),1,{})
table.sort(u,function(v,w)
return r.Mover:DistanceTo(v.Position)<r.Mover:DistanceTo(w.Position)
end)
for _,w in u do
if not p()or self:MustYield()then
return
end
self:SetStatus("Taking quest: %s",w.Name)
if w.Giver or r.Mover:DistanceTo(w.Position)<=i+2 or r.Travel:GoTo(w.Position,i,p)then
local x=w.Giver and self.Oasis:Accept(w.Giver,p)or self:Take(w.Id)
if not x.ok and p()then
self.Refused[w.Id..w.Window]=true
warn("[Ascendia] quest refused:",w.Id,x.message)
end
task.wait(0.4)
end
end
r.Travel:SettleHere(p)
return 0.5
end
function h:Take(p)
local q
for _=1,4 do
q=self.App.Game:Request("Quests",{Action="Take",Id=p})
if q.ok or not tostring(q.message):find("quest board")then
break
end
task.wait(0.7)
end
return q
end
function h:Work(p)
while p()and not self:MustYield()and self.App.Game:Character()do
local q=self:Plan()
local r=self:VisitNow(q)
if r then
self:SetStatus("%s: heading to %s",r.Definition.Name,r.Definition.Objective.Label or"location")
self.Phase="Interact"
self.Visitor:Complete(r.Id,r.Definition,p)
self.Phase=nil
elseif next(q.Mobs)then
self:Hunt(q.Mobs,table.concat(q.Labels,", "),p)
else
return 0.1
end
end
end
function h:CancelNext(p)
if not self.Settings.CancelBlocked then
return false
end
for _,r in p do
if r.CanCancel and not self.Uncancellable[r.Id]then
self:SetStatus("Cancelling %s (%s)",r.Name,r.Reason)
if self.App.Game:Request("Quests",{Action="Abandon",Id=r.Id}).ok then
return true
end
self.Uncancellable[r.Id]=true
end
end
return false
end
function h:CancelAll()
for p in self.App.Data:ActiveQuests()do
self.App.Game:Request("Quests",{Action="Abandon",Id=p})
end
end
return h
end
a["Features/AutoCraft"]=function()
local d=c("Features/Feature")
local e=d.extend("Auto Craft",2)
local f=17
local g=14.5
local h=50
local i=6
function e.new(j,k)
local self=d.init(e,j,k)
self.Made={}
return self
end
function e.Options(j)
local k,l=j.Game.Recipes,{}
for _,n in j.Game:Call(k.FloorOrder)do
local o={}
for _,q in k.List[n].Materials do
table.insert(o,("%s x%d"):format(j.Game:DisplayName(q[1]),q[2]))
end
table.insert(l,{
Value=n,
Text=("%s (Lv %d)"):format(j.Game:DisplayName(n),j.Game:Call(k.Level,n)),
Detail=table.concat(o,", ")..(" | %d Marks"):format(k.List[n].Marks),
})
end
return l
end
function e:OnStart()
table.clear(self.Made)
end
function e:FindSource(k)
local l=self.App
local m=l.Data:Level()+self.Settings.LevelTolerance
local n,o=nil,0
for _,q in l.Game.MobFolder:GetChildren()do
local r=l.Game:MobData(q.Name)
if r and(r.level or math.huge)<=m and(self.Settings.FarmBosses or not(r.boss or r.miniboss))then
local s=0
if k=="Marks"then
s=r.marks and(r.marks.minimum+r.marks.maximum)/2 or 0
else
for _,u in r.drops or{}do
if u.itemId==k then
local v=u.minimumAmount or 1
s+=(u.chance or 1)*(v+(u.maximumAmount or v))/2
end
end
end
local t=s/((r.health or 50)/l.Data:Dps()+i)
if t>o and l.World:CanReach(q.Name)then
n,o=q.Name,t
end
end
end
return n
end
function e:Plan(k)
local l=self.App
local m,n=l.Game.Recipes,l.Data
local o=m.Get(k)
local p=l.Game:Call(m.Level,k)
if l.Game:Call(m.Locked,k)then
return"Skip","not available yet"
elseif n:Level()<p then
return"Skip","needs Lv "..p
end
local q,r,s=nil,nil,nil
for _,u in o.Materials do
local v,w=u[1],u[2]-n:Material(u[1])
if w>0 then
local x=self.Settings.BuyMaterials and l.World:MerchantPrice(v)
if x then
if n:Marks()>=x*w then
q=q or{v,w}
else
s="Marks"
end
else
local y=self:FindSource(v)
if not y then
return"Skip",("%s: no mob within your level"):format(l.Game:DisplayName(v))
end
r=r or{y,v}
end
end
end
if r then
return"Farm",r[1],r[2]
elseif s or(not q and n:Marks()<o.Marks)then
local t=self:FindSource("Marks")
if t then
return"Farm",t,"Marks"
end
return"Skip","not enough Marks"
elseif q then
return"Buy",q[1],q[2]
end
return"Craft"
end
function e:Step(k)
if#self.Settings.Items==0 then
self:SetStatus("Select items to craft")
return 1
end
local l={}
for _,n in self.Settings.Items do
if(self.Made[n]or 0)<self.Settings.Amount then
local o,p,q=self:Plan(n)
if o~="Skip"then
if self:TakeBody(k)then
self[o](self,n,k,p,q)
end
return 0.3
end
table.insert(l,("%s (%s)"):format(self.App.Game:DisplayName(n),p))
end
end
if#l==0 then
self:Stop("Done: all items crafted")
return
end
self:SetStatus("Skipped: %s",table.concat(l,", "))
return 5
end
function e:Farm(k,l,m,n)
local o=self.App
local p=n=="Marks"and"Marks"or o.Game:DisplayName(n)
self:Hunt({[m]=true},("%s needs %s"):format(o.Game:DisplayName(k),p),l)
end
function e:Buy(_,l,m,n)
local o=self.App
n=math.min(n,h)
self:SetStatus("Buying %s x%d",o.Game:DisplayName(m),n)
if o.Travel:GoTo(o.World:Merchant().Position,g,l)then
local p=o.Game:Request("Merchant",{Action="Buy",Item=m,Amount=n})
if not p.ok then
self:SetStatus("Purchase failed: %s",tostring(p.message))
task.wait(3)
end
end
end
function e:Craft(k,l)
local m=self.App
self:SetStatus("Crafting %s",m.Game:DisplayName(k))
if not self:GoToForge(l)then
return
end
local n=m.Game:ForgeRequest({Action="Craft",Id=k})
if n.ok then
self.Made[k]=(self.Made[k]or 0)+1
else
self:SetStatus("Failed: %s",tostring(n.message))
task.wait(3)
end
task.wait(m.Game.Upgrades.HoldSeconds)
end
function d:GoToForge(k)
local l=self.App
local m=l.World:Forge()
if not m then
error("No forge found on this floor")
end
if not l.Game.Forge.Near then
l.Travel:GoTo(m,f,k)
local n=os.clock()+2
while k()and not l.Game.Forge.Near and os.clock()<n do
task.wait(0.1)
end
end
while k()and l.Game.Forge.Near and(l.Game.Player:GetAttribute("CombatUntil")or 0)>l.Game:Now()do
self:SetStatus("Waiting to leave combat...")
task.wait(0.3)
end
return k()and l.Game.Forge.Near
end
return e
end
a["Features/AutoEquip"]=function()
local d=c("Features/Feature")
local e=d.extend("Auto Equip Best",0)
e.AccessoryGoals={"Balanced","Defense","Health Regen","Stamina Regen"}
local f=2
local g=20
local h={Misc=true,Pet=true}
function e.new(i,j)
local self=d.init(e,i,j)
self.Refused={}
return self
end
function e.ClassOptions(i)
local j,k={},{}
for _,m in i.Game:Call(i.Game.Weapons.All)do
local n=m.Data.Class
if n and not j[n]then
j[n]=true
table.insert(k,{Value=n,Text=n})
end
end
table.sort(k,function(l,m)
return l.Text<m.Text
end)
return k
end
function e:Usable(j)
return j.LevelRequirement<=self.App.Data:Level()and(self.Refused[j.Id]or 0)<os.clock()
end
local function i(j,k)
local l,m=nil,-math.huge
for _,o in j do
local p=k(o)
if p>m or p==m and o.Equipped then
l,m=o,p
end
end
return l
end
function e:BestWeapon()
local k,l=self.Settings.Classes,{}
for _,n in self.App.Data:Weapons()do
if self:Usable(n)
and(#k==0 or table.find(k,n.Class))
and(self.Settings.AllowBows or not n.NeedsArrows)then
table.insert(l,n)
end
end
return i(l,function(m)
return m.Dps
end)
end
function e:BestArmor()
local k={}
for _,m in self.App.Data:Gear("Armors")do
if self:Usable(m)then
table.insert(k,m)
end
end
local l=self.App.Data:BaseHealth()
return i(k,function(m)
return(l+(m.Data.Health or 0))/(1-math.min(m.Data.Defense or 0,0.9))
end)
end
function e:AccessoryScore(k)
local l,m=k.Data,self.Settings.AccessoryGoal
local n,o,p=l.Defense or 0,l.HealthRegen or 0,l.StaminaRegen or 0
local q=n+o+p
if m=="Defense"then
return n+q*0.01
elseif m=="Health Regen"then
return o+q*0.01
elseif m=="Stamina Regen"then
return p+q*0.01
end
return q
end
function e:BestAccessories()
local k={}
for _,m in self.App.Data:Gear("Accessories")do
if self:Usable(m)then
table.insert(k,m)
end
end
table.sort(k,function(l,m)
local n,o=self:AccessoryScore(l),self:AccessoryScore(m)
if n~=o then
return n>o
elseif l.Equipped~=m.Equipped then
return l.Equipped
end
return l.Id<m.Id
end)
local l,m,n={},{},0
for _,p in k do
local q=p.Data.Slot or"Body"
if not m[q]and(h[q]or n<2)then
m[q]=true
l[p.Id]=p
n+=h[q]and 0 or 1
end
end
return l
end
function e:Plan()
if self.Settings.Weapon then
local k=self:BestWeapon()
if k and not k.Equipped then
return{Action="Equip",Id=k.Id},k,"Equip"
end
end
if self.Settings.Armor then
local k=self:BestArmor()
if k and not k.Equipped then
return{Action="EquipArmor",Id=k.Id},k,"Equip"
end
end
if self.Settings.Accessories then
return self:PlanAccessory()
end
return nil
end
function e:PlanAccessory()
local k,l=self:BestAccessories(),nil
for _,n in k do
if not n.Equipped then
l=n
break
end
end
if not l then
return nil
end
local m=l.Data.Slot or"Body"
local n,o=0,nil
for _,q in self.App.Data:Gear("Accessories")do
local r=q.Data.Slot or"Body"
if q.Equipped then
if r==m then
return{Action="UnequipAccessory",Id=q.Id},q,"Unequip"
elseif not h[r]then
n+=1
o=not k[q.Id]and q or o
end
end
end
if not h[m]and n>=2 and o then
return{Action="UnequipAccessory",Id=o.Id},o,"Unequip"
end
return{Action="EquipAccessory",Id=l.Id},l,"Equip"
end
function e:Step(k)
local l,m,n=self:Plan()
if not l then
self:SetStatus("Best gear on: %s",self:Summary())
return f
end
self:SetStatus("%s %s",n,m.Name)
local o=self.App.Game:Request("Inventory",l)
if not o.ok then
self.Refused[m.Id]=os.clock()+g
self:SetStatus("%s refused: %s",m.Name,tostring(o.message))
return 1
end
local p=os.clock()+3
while k()and os.clock()<p and self.App.Data:IsEquipped(m.Id)~=(n=="Equip")do
task.wait(0.1)
end
return 0.3
end
function e:Summary()
local k={}
for _,m in{self.App.Data:Weapons(),self.App.Data:Gear("Armors"),self.App.Data:Gear("Accessories")}do
for _,o in m do
if o.Equipped then
table.insert(k,o.Dps and("%s (DPS %.1f)"):format(o.Name,o.Dps)or o.Name)
end
end
end
return table.concat(k,", ")
end
return e
end
a["Features/AutoMastery"]=function()
local d=c("Features/Feature")
local e=d.extend("Auto Mastery",0)
e.Goals={"Damage first","Skills first","Cheapest first"}
e.Categories={"Weapon","Movement","Ki","Blessing","Race"}
e.SharedFirst={"Best value","Movement","Ki","Blessing","Race"}
local f=3
local g=60
local h=0.5
local i={
Damage=1,AttackSpeed=1,CritChance=0.6,CritDamage=0.15,SkillCooldown=0.3,ProjectileSpeed=0.05,
MoveSpeed=0.15,WalkSpeed=0.006,SprintBuild=0.05,DashSpeed=0.1,DashCooldown=0.1,DashStamina=0.1,
}
local j=0.5
local k=0.5
local l={["Damage first"]=3,["Skills first"]=1000}
function e.new(m,n)
local self=d.init(e,m,n)
self.Trees=m.Game.SkillTrees
self.Refused={}
self.Count=0
return self
end
function e:OnStart()
self.Count=0
table.clear(self.Refused)
end
function e:Active()
local n=self.App
local o=n.Game.Player
local p=o:GetAttribute("StandRealWeapon")
if typeof(p)~="string"or p==""then
p=n.Data:Value("","Equipment","Weapon")
end
return n.Game:Call(self.Trees.Resolve,{
WeaponData=p~=""and n.Game:Call(n.Game.Weapons.GetByName,p)or nil,
Race=o:GetAttribute("Race"),
Blessing=o:GetAttribute("Blessing"),
})
end
function e:Learned(n)
local o=self.App.Data
local p=self.Trees.Decode(o:Value("","SkillTrees",n))
return self.Trees.WithGiven(n,p,o:Value("","KeptNodes",n))
end
function e:Points(n)
local o,p=self.App.Data,{}
local q=o:Node("SkillTrees")
for _,s in q and q:GetChildren()or{}do
if s:IsA("StringValue")then
p[s.Name]=s.Value
end
end
return self.Trees.Available(n,o:Level(),o:Value(0,"BonusSkillPoints"),p)
end
function e:Allowed(n,o)
local p=self.App.Game.Player
if o.Kind=="Sealed"or n.Sealed
or not self.App.Game:Call(self.Trees.RaceAllows,o,p:GetAttribute("Race"))
or o.Lineage and o.Lineage~=p:GetAttribute("Lineage")
or(self.Refused[n.Id.."/"..o.Id]or 0)>os.clock()then
return false
end
return self.Settings.UseRare or not(o.Moonstones or o.Materials)
end
function e:Lacking(n)
local o,p=self.App.Data,self.Trees.MarkCost(n)
local q=p+self.Settings.KeepMarks-o:Marks()
if p>0 and q>0 then
return("%d more Marks"):format(q)
elseif n.Moonstones and o:Material("Moonstone")<n.Moonstones then
return("%d more Moonstone"):format(n.Moonstones-o:Material("Moonstone"))
end
for r,s in n.Materials or{}do
if o:Material(r)<s then
return("%d more %s"):format(s-o:Material(r),self.App.Game:DisplayName(r))
end
end
return nil
end
function e:Value(n)
local o=self.Settings.Goal
if o=="Cheapest first"then
return 1
end
local p=n.Skill and l[o]or 0
for q,r in n.Effects or{}do
p+=(i[q]or 0.1)*r*100
end
for q,r in n.Boost or{}do
p+=q:find("Damage")and math.min(r,0.2)*100*k or j
end
return p
end
function e:Paths(n,o)
local p={}
local function q(r)
return o[r]and{Nodes={},Cost=0}or p[r]
end
local function r(s,t)
local u={[s]=true}
if t.Requires then
for _,w in t.Requires do
local x=q(w)
if not x then
return nil
end
for y in x.Nodes do
u[y]=true
end
end
elseif t.Kind~="Root"and not t.Start then
local v=nil
for _,x in n.Neighbors[s]or{}do
local y=q(x)
if y and not y.Nodes[s]and(not v or y.Cost<v.Cost)then
v=y
end
end
if not v then
return nil
end
for w in v.Nodes do
u[w]=true
end
end
local v=0
for w in u do
v+=n.Nodes[w].Cost or 0
end
return{Nodes=u,Cost=v}
end
local s=true
while s do
s=false
for t,u in n.Nodes do
if not o[t]and self:Allowed(n,u)then
local v=r(t,u)
if v and(not p[t]or v.Cost<p[t].Cost)then
p[t]=v
s=true
end
end
end
end
return p
end
function e:FirstOpen(n,o,p)
local q=self.App.Game.Player
local r=nil
for s in p.Nodes do
local t=n.Nodes[s]
if not self.App.Game:Call(self.Trees.Blocker,n.Id,o,s,q:GetAttribute("Race"),q:GetAttribute("Lineage"))
and(not r or t.Cost<r.Cost or t.Cost==r.Cost and s<r.Id)then
r=t
end
end
return r
end
function e:Choose(n)
local o,p,q=nil,0,nil
for _,s in n do
local t,u=self.Trees.Trees[s],self:Learned(s)
for v,w in self:Paths(t,u)do
local x=0
for y in w.Nodes do
x+=self:Value(t.Nodes[y])
end
local y=(self.Settings.Goal=="Cheapest first"and 1 or x)/math.max(w.Cost,0.5)
if t.Category==self.Settings.SharedFirst then
y*=1e6
end
if y>p or o and y==p and s..v<o.Key then
local z=self:FirstOpen(t,u,w)
local A=z and self:Lacking(z)
if A then
local B=self.Trees.MarkCost(z)
if not q or B<q.Marks or B==q.Marks and z.Name<q.Node.Name then
q={Node=z,Marks=B,Lacking=A}
end
elseif z then
o,p={Tree=t,Node=z,Key=s..v},y
end
end
end
end
return o,q
end
function e:Next()
local n,o,p=self:Active(),{},{}
for _,r in e.Categories do
local s=n[r]
if s and self.Trees.Trees[s]and table.find(self.Settings.Trees,r)then
table.insert(self.Trees.HasOwnPool(s)and o or p,s)
end
end
local q={}
for _,s in{o,p}do
local t,u=self:Choose(s)
if t then
local v=self:Points(t.Tree.Id)
if v>=t.Node.Cost then
return t
end
table.insert(q,("%s needs %d more points"):format(t.Node.Name,t.Node.Cost-v))
elseif u then
table.insert(q,("%s needs %s"):format(u.Node.Name,u.Lacking))
end
end
if#q==0 then
for _,s in self.Refused do
if s>os.clock()then
return nil,"the server refused a skill, trying again soon"
end
end
end
return nil,#q>0 and table.concat(q,", ")or"everything available is learned"
end
function e:Step(n)
if#self.Settings.Trees==0 then
self:SetStatus("Select at least one tree")
return 1
end
local o,p=self:Next()
if not o then
self:SetStatus("Learned %d. Waiting: %s",self.Count,p)
return f
end
local q,r=o.Tree,o.Node
self:SetStatus("Learning %s (%s)",r.Name,q.Name)
local s=self.App.Game:Request("Skills",{Action="Unlock",Tree=q.Id,Node=r.Id})
if not s.ok then
self.Refused[q.Id.."/"..r.Id]=os.clock()+g
self:SetStatus("%s refused: %s",r.Name,tostring(s.message))
return f
end
self.Count+=1
local t=os.clock()+3
while n()and os.clock()<t and not self:Learned(q.Id)[r.Id]do
task.wait(0.1)
end
return h
end
function e:Summary()
local n,o={},self:Active()
for _,q in e.Categories do
local r=o[q]and self.Trees.Trees[o[q]]
if r then
local s,t,u=self:Learned(r.Id),0,0
for v in r.Nodes do
t+=1
u+=s[v]and 1 or 0
end
table.insert(n,("%s: %s %d/%d, %d %s points left"):format(q,r.Name,u,t,
self:Points(r.Id),self.Trees.HasOwnPool(r.Id)and"weapon"or"shared"))
end
end
return table.concat(n,"\n")
end
return e
end
a["Features/AutoMainQuest"]=function()
local d=c("Features/Feature")
local e=d.extend("Auto Main Quest",1.5)
e.RunsTutorial=true
local f=Vector3.new(2227,16.65,837.9)
local g=180
local h=24
function e.new(i,j)
return d.init(e,i,j)
end
function e:Flag(...)
return self.App.Data:Value(false,"Guide",...)==true
end
function e:IsActive(j)
return self.App.Data:ActiveQuests()[j]~=nil
end
function e:Stage()
local j=self.App
local k=j.Game.Onboarding
local l=j.Quest.Visitor
local m=j.Tutorial:Next()
if m then
return"FollowTutorial",m
end
for _,o in{"FindLazyDave","FindDaveSpot","WardenAttune","ReturnToGate"}do
if self:IsActive(o)and l:Ready(o)and not(o=="ReturnToGate"and not self:Flag("LazyDown"))then
return o=="ReturnToGate"and"MeetOrvyn"or"Visit",o
end
end
if l:DaveWaiting()then
return"TalkToDave"
elseif not self:Flag("LazyDown")then
if j.Data:Level()<k.Lazy.Level then
return nil,("Waiting for level %d to fight Lazy"):format(k.Lazy.Level)
end
local n,o=j.World:BossReady(k.Lazy.Mob)
if not n then
return nil,("Lazy respawns in %ds"):format(o)
end
return"FightLazy"
elseif not self:Flag("Scenes","Halt")then
if os.clock()<(self.SceneRetryAt or 0)then
return nil,"Orvyn scene did not start, retrying soon"
end
return"MeetOrvyn"
end
return"Finished"
end
function e:Step(j)
if(workspace:GetAttribute("Floor")or 1)~=1 then
self:Stop("The main story is on Floor 1")
return
end
if self.App.Loot:HasChest()then
self:TakeBody(j)
return 0.3
end
local k,l=self:Stage()
if not k then
self:SetStatus(l)
return 2
elseif k=="Finished"then
self:Stop("Done: story complete up to the Tower (Lv 34+ dungeon)")
return
end
if self:TakeBody(j)and self.App.Game:Character()then
self[k](self,self:UntilChest(j),l)
end
return 0.3
end
function e:FollowTutorial(j,k)
self.App.Tutorial:Run(k,self,j)
end
function e:Visit(j,k)
local l=self.App.Game.Quests.Definitions[k]
self:SetStatus("%s",l.Name)
self.App.Quest.Visitor:Complete(k,l,j)
end
function e:TalkToDave(j)
self:SetStatus("Talking to Lazy Dave")
self.App.Quest.Visitor:TalkToDave(j)
end
function e:TakeLazyQuest(j)
local k=self.App
local l,m=k.Game.Quests,k.Game.Onboarding.Lazy.Quest
local n=l.MinibossHour(k.Game:Now())
local o=k.Places:Boards().Town
if not o
or self.AskedHour==n
or k.Arena:Inside()
or self:IsActive(m)
or k.Data:Value(nil,"Quests","Taken",m)==n
or not table.find(l.MinibossOffers(n,"Town"),m)
or k.Quest:Plan().Slots>=l.MaxActive then
return
end
self:SetStatus("Taking quest: Miniboss: Lazy")
if k.Travel:GoTo(o,h,j)then
self.AskedHour=n
k.Quest:Take(m)
end
end
function e:FightLazy(j)
self:TakeLazyQuest(j)
if j()then
self:Hunt({[self.App.Game.Onboarding.Lazy.Mob]=true},"Main quest",j)
end
end
function e:MeetOrvyn(j)
local k=self.App
self:SetStatus("Meeting Orvyn at the Azure Gate")
if not k.Travel:GoTo(f,0,j)then
return
end
local l=k.Game.Player
local m,n=os.clock()+12,false
while j()and not self:Flag("Scenes","Halt")and os.clock()<m do
if not n and l:GetAttribute("GuideScene")~=nil then
n=true
m=os.clock()+g
self:SetStatus("Watching Orvyn's scene")
end
k.Quest.Visitor:PressNext()
task.wait(0.2)
end
k.Quest.Visitor:WaitScene(j)
if not self:Flag("Scenes","Halt")then
self.SceneRetryAt=os.clock()+60
end
end
return e
end
a["Features/AutoBeacon"]=function()
local d=c("Features/Feature")
local e=d.extend("Auto Unlock Beacons",1.6)
local f=3
function e.new(g,h)
return d.init(e,g,h)
end
function e:OnStart()
self.Tries={}
end
function e:Next()
local h=self.App
local i,j=h.Places:Beacons(true),{}
local k,l=nil,math.huge
for _,n in h.Game.Beacons.Order do
if not h.Travel:Attuned(n)then
local o=i[n]
local p=o and h.World:Distance(o)
local q=o and h.World.Gates:Blocks(o)
if q then
table.insert(j,("%s (%s)"):format(h.Game.Beacons.List[n].Name,q))
elseif not o or(self.Tries[n]or 0)>=f then
table.insert(j,h.Game.Beacons.List[n].Name)
elseif p<l then
k,l=n,p
end
end
end
return k,j
end
function e:Step(h)
local i,j=self:Next()
if not i then
self:Stop(#j==0 and"Done: all beacons unlocked"or"Could not unlock: "..table.concat(j,", "))
return
end
if self:TakeBody(h)and self.App.Game:Character()then
self:SetStatus("Unlocking %s",self.App.Game.Beacons.List[i].Name)
if not self.App.Travel:UseBeacon(i,self:UntilChest(h))and not self.App.Loot:HasChest()then
self.Tries[i]=(self.Tries[i]or 0)+1
end
end
return 0.5
end
return e
end
a["Quest/Tutorial"]=function()
local d=game:GetService("PathfindingService")
local e=c("Core/Keys")
local f=c("Features/AutoCraft")
local g={}
g.__index=g
local h="LeatherArmor"
local i=12
local j=600
local k=12
local l=Vector3.new(1,0,1)
function g.new(m)
return setmetatable({App=m,Story=m.Game.Onboarding,WorkedAt={}},g)
end
function g:Current()
if(workspace:GetAttribute("Floor")or 1)~=1 then
return nil
end
local n=self.App.Game.Player:GetAttribute("GuideStep")
if n=="Offer"or n=="RevealChest"then
return{Id=n}
elseif n=="Wait"and self.App.Data:Value("","Equipment","WeaponId")==""then
return{Id="ChooseWeapon"}
end
for _,p in self.Story.Steps do
if p.Id==n then
return p
end
end
return nil
end
function g:Blocks()
local n=self:Current()
return n~=nil and not n.Free and not self:GaveUp(n.Id)
end
function g:GaveUp(n)
local o=self.WorkedAt[n]
return n~="ChooseWeapon"and o~=nil and os.clock()-o>j
end
function g:Active(n)
return self.App.Game.Player:GetAttribute("GuideStep")==n
end
function g:Next()
local n=self:Current()
if not n or self:GaveUp(n.Id)then
return nil
end
if n.Id=="Gather"or n.Id=="ShieldForge"then
if self.App.Craft:Plan(self.Story.Shield)=="Skip"then
return nil
end
end
return n.Id
end
function g:Run(n,o,p)
self.WorkedAt[n]=self.WorkedAt[n]or os.clock()
if n=="ChooseWeapon"then
o:SetStatus("Choose your starting weapon first")
task.wait(1)
return
end
o:SetStatus("Tutorial: %s",n)
local function q()
return p()and self:Active(n)
end
local r=self[n]
if r then
r(self,o,q)
end
self:WaitUntil(function()
return not self:Active(n)
end,1.5,p)
end
function g:WaitUntil(n,o,p)
local q=os.clock()+o
while p()and not n()and os.clock()<q do
task.wait(0.1)
end
return n()
end
function g:Offer()
self.App.Game:Request("Guide",{Action="Play"})
end
function g:Board(_,o)
self.App.Travel:GoTo(self.Story.Places.Board,i,o)
end
function g:Take(n,o)
local p=self.App
if not p.Travel:GoTo(self.Story.Places.Board,i,o)then
return
end
for _,r in n do
if o()and p.Data:ActiveQuests()[r]==nil then
p.Quest:Take(r)
task.wait(0.4)
end
end
end
function g:TakeQuests(_,o)
self:Take(self.Story.BoardQuests.TakeQuests,o)
end
function g:BoarTrouble(_,o)
self:Take(self.Story.BoardQuests.BoarTrouble,o)
end
function g:Pin(n)
for _,p in n do
self.App.Game:Request("Quests",{Action="Pin",Id=p,Pinned=true})
end
end
function g:PinQuests()
self:Pin(self.Story.BoardQuests.TakeQuests)
end
function g:PinBoar()
self:Pin(self.Story.BoardQuests.BoarTrouble)
end
function g:CloseMenu(n)
local o=self.App.Game
if not o.Menu.IsOpen then
o:Call(o.Menu.Open)
task.wait(0.5)
end
if n()then
o:Call(o.Menu.Close)
end
end
function g:CloseBoard(_,o)
self:CloseMenu(o)
end
function g:CloseForge(_,o)
self:CloseMenu(o)
end
function g:DrawWeapon(_,o)
local p=self.App.Game
if p:HasState("WeaponEquipped")then
p:Call(p.Weapon.Unequip)
task.wait(1)
end
self:WaitUntil(function()
return self.App.Fighter:EnsureWeapon()
end,4,o)
end
function g:PressKey(n,o)
e.Press(self.App.Game.Player,n,o)
task.wait(0.05)
end
function g:Sprint(_,o)
local p,q,r=self.App.Game:Character()
local s=d:CreatePath()
s:ComputeAsync(r.Position,self.Story.Places.Slimes)
local t=os.clock()+k
local u=0
for v,w in s:GetWaypoints()do
if v>1 then
local x=os.clock()+2
q:MoveTo(w.Position)
q.Jump=w.Action==Enum.PathWaypointAction.Jump
while o()and os.clock()<math.min(t,x)
and((r.Position-w.Position)*l).Magnitude>3 do
task.wait(0.05)
if not p:GetAttribute("Sprinting")and os.clock()-u>2 then
u=os.clock()
self:PressKey("SprintKey","LeftShift")
end
end
end
if not o()or os.clock()>=t then
break
end
end
q:MoveTo(r.Position)
if p:GetAttribute("Sprinting")then
self:PressKey("SprintKey","LeftShift")
end
end
function g:Dodge()
self:PressKey("DodgeKey","F")
task.wait(1.5)
end
function g:Parry(n,o)
local p=self.App
local q={[self.Story.Foes.Parry]=true}
local r=p.World:NearestMob(q)
if not r then
n:Patrol(q,"Tutorial",o)
return
end
p.Fighter:EnsureWeapon()
p.Threats.Lesson=true
p.Mover:Follow(function()
return p.Fighter:AttackCFrame(r,6)
end)
self:WaitUntil(function()
return p.Fighter:NeedsRest()or not r.Parent or not p.Game:Character()
end,15,o)
p.Mover:Stop()
p.Threats.Lesson=false
n:ReadyToFight(o)
end
function g:Slimes(n,o)
n:Hunt({[self.Story.Foes.Slimes]=true},"Tutorial",o)
end
function g:Boars(n,o)
n:Hunt({[self.Story.Foes.BoarTrouble]=true},"Tutorial",o)
end
function g:Blacksmith(n,o)
n:GoToForge(o)
end
function g:ShieldSmith(n,o)
n:GoToForge(o)
end
function g:Forge(n,o,p)
if not o:GoToForge(p)then
return
end
local q=self.App.Game:ForgeRequest({Action="Craft",Id=n})
if not q.ok then
o:SetStatus("Tutorial: forge refused: %s",tostring(q.message))
task.wait(2)
end
end
function g:Craft(n,o)
self:Forge(h,n,o)
end
function g:Equip()
for _,o in self.App.Data:Gear("Armors")do
if o.ItemId==h then
self.App.Game:Request("Inventory",{Action="EquipArmor",Id=o.Id})
return
end
end
end
function g:Reveal(_,o)
local p=self.App
for _,r in{self.Story.RevealPathPoint,self.Story.RevealSpot,self.Story.Places.Boars}do
if o()then
p.Travel:GoTo(r,0,o)
p.Quest.Visitor:WaitScene(o)
task.wait(0.5)
end
end
end
function g:RevealChest(_,o)
self.App.Quest.Visitor:WaitScene(o)
end
function g:Gather(n,o)
local p=self.Story.Shield
local q,r,s=self.App.Craft:Plan(p)
if q=="Farm"or q=="Buy"then
f[q](n,p,o,r,s)
elseif q=="Craft"then
self:Forge(p,n,o)
end
end
g.ShieldForge=g.Gather
return g
end
a["Features/AutoFarm"]=function()
local d=c("Features/Feature")
local e=d.extend("Auto Farm Mobs",0.5)
function e.new(f,g)
return d.init(e,f,g)
end
function e.Options(f)
local g={}
for _,i in f.Game.MobFolder:GetChildren()do
local j=f.Game:MobData(i.Name)
if typeof(j)=="table"and j.level and f.World:CanReach(i.Name)then
local k={}
for _,m in j.drops or{}do
local n=f.Game:DisplayName(m.itemId)
if not table.find(k,n)then
table.insert(k,n)
end
end
table.insert(g,{
Value=i.Name,
Text=("%s  Lv %d%s"):format(j.displayName or i.Name,j.level,f.World:IsBoss(i.Name)and"  [Boss]"or""),
Detail=("HP %d | %s"):format(j.health or 0,#k>0 and table.concat(k,", ")or"No item drops"),
Level=j.level,
})
end
end
table.sort(g,function(h,i)
if h.Level~=i.Level then
return h.Level<i.Level
end
return h.Text<i.Text
end)
return g
end
function e:OnStart()
self.Count=0
end
function e:Wanted()
return self.Settings.Mobs
end
function e:Counts(g)
return table.find(self.Settings.Mobs,g)~=nil
end
function e:OnKill(g)end
function e:Targets()
local g=self.App.World
local h,i,j={},"Selected mobs are out of reach",math.huge
for _,l in self:Wanted()do
if g:CanReach(l)then
local m,n=g:BossReady(l)
if m then
h[l]=true
elseif n<j then
j=n
i=("%s respawns in %ds"):format(l,n)
end
end
end
if next(h)then
return h
end
return nil,i
end
function e:Step(g)
local h=self.Settings.KillLimit
if#self:Wanted()==0 then
self:SetStatus(self.Bosses and"Select a boss"or"Select mobs to farm")
return 1
elseif h>0 and self.Count>=h then
self:Stop(("Done: %d kills"):format(self.Count))
return
elseif not self.App.Game:Character()then
self:SetStatus("Waiting for respawn...")
return 1
end
local i,j=self:Targets()
if not i then
self:SetStatus("%s",j)
return 2
end
if self:TakeBody(g)then
local k=h>0 and("%d/%d kills"):format(self.Count,h)or("%d kills"):format(self.Count)
if self:Hunt(i,k,self:UntilChest(g))=="Killed"and self:Counts(self.Fought)then
self.Count+=1
self:OnKill(self.Fought)
end
end
return 0.05
end
return e
end
a["Features/AutoTower"]=function()
local d=c("Features/Feature")
local e=c("Core/World")
local f=d.extend("Auto Tower",1.2)
f.Floor=1
f.Bosses={"Vorgath","Bramwell"}
f.Enemies={"Beholder","MossShaman"}
f.FinalBoss="Bramwell"
f.WorldGate="WorldGate"
local g,h=60,110
local i=20
local j=90
local k=3
local l=10
local m=5
local n=3
local o=15
function f.new(p,q)
return f.init(f,p,q)
end
function f.init(p,q,r)
local self=d.init(p,q,r)
self.Sight=RaycastParams.new()
self.Sight.FilterType=Enum.RaycastFilterType.Include
self.Sight.RespectCanCollide=true
return self
end
function f:OnStart()
self.Count=0
self.DoorFails=0
self.GateTries=0
self.GateMessage=nil
end
function f:Wants(q)
return table.find(self.Settings.Bosses,q)~=nil
end
function f:BossStatus()
local q={}
for _,s in self.Bosses do
local t,u=self.App.World:BossReady(s)
table.insert(q,("%s: %s"):format(s,t and"alive"or("respawns in %ds"):format(u)))
end
if self.GateMessage then
table.insert(q,"World Gate: "..self.GateMessage)
end
return table.concat(q,"  |  ")
end
function f:IsTarget(q)
local r=q:GetAttribute("MobType")
return self:Wants(r)or table.find(self.Settings.Enemies,r)~=nil
end
function f:NearbyEnemy()
local q,r=self.App.World,self.App.World:Origin()
self.Sight.FilterDescendantsInstances={workspace:FindFirstChild(self.App.Tower.Folder)}
local s,t=nil,math.huge
for _,v in workspace.Alive.Mobs:GetChildren()do
local w=self:Wants(v:GetAttribute("MobType"))
if self:IsTarget(v)and e.IsAlive(v)and not q:IsIgnored(v)then
local x=v.HumanoidRootPart.Position-r
local y=x.Magnitude
if y<math.min(t,w and h or g)
and math.abs(x.Y)<i
and(w or not(q.Settings.AvoidContested and q:IsContested(v))
and not workspace:Raycast(r,x,self.Sight))then
s,t=v,y
end
end
end
return s
end
function f:Step(q)
if(workspace:GetAttribute("Floor")or 1)~=self.Floor then
self:Stop("No supported tower on this floor")
return
elseif#self.Settings.Bosses==0 then
self:SetStatus("Select at least one boss")
return 1
elseif not self:TakeBody(q)then
return
end
while q()and not self:MustYield()and#self.Settings.Bosses>0 do
self:Advance(q)
task.wait(0.1)
end
end
function f:Advance(q)
local r,s=self.App,self.Settings.KillLimit
if not r.Game:Character()then
self:SetStatus("Waiting for respawn...")
task.wait(1)
elseif s>0 and self.Count>=s then
self:Stop(("Done: %d boss kills"):format(self.Count))
elseif not self:ReadyToFight(q)then
return
elseif not r.Tower:Inside()then
self:SetStatus("Heading to the tower")
self:Door(r.Travel:GoTo(r.Tower.Gate,8,q)and r.Tower:Enter(q),q)
else
local t=self:NearbyEnemy()
if t then
self:Engage(t,q)
else
self:Travel(q)
end
end
end
function f:Engage(q,r)
local s=q:GetAttribute("MobType")
local t=self:Fight(q,("Tower, %d boss kills"):format(self.Count),r)
if t=="Killed"and self:Wants(s)then
self.Count+=1
if s==self.FinalBoss and self.Settings.AttuneGate then
local u=os.clock()+m
while r()and not self:FinalBossBeaten()and os.clock()<u do
task.wait(0.2)
end
if self:CanAttune()then
self:AttuneGate(r)
end
end
end
end
function f:Door(q,r)
if q then
self.DoorFails=0
elseif r()and(self.App.Tower.Notice or""):find("Come back in",1,true)then
self:SetStatus("%s",self.App.Tower.Notice)
local s=os.clock()+o
while r()and os.clock()<s do
task.wait(0.2)
end
elseif r()and self.App.Game:Character()then
self.DoorFails+=1
local s=self.App.Tower.Notice
local t=s or self.App.Tower.Trouble or"could not reach it"
if self.DoorFails>=(s and k or l)then
self:Stop("Door did not open: "..t)
else
self:SetStatus("Door did not open (%s), trying again",t)
end
task.wait(2)
end
end
function f:Travel(q)
local r=self.App
local s=r.Tower
local t,u=r.World:BossReady("Vorgath")
local v,w=r.World:BossReady("Bramwell")
local x,y=self:Wants("Vorgath"),self:Wants("Bramwell")
local function z()
return q()and not self:NearbyEnemy()and not r.Loot:HasChest()
end
local A=self:CanAttune()
if r.Loot:HasChest()then
r.Loot:OpenChests(q)
elseif s:InLower()and A and not(y and v)then
self:SetStatus("Heading to the World Gate")
if s:Walk(r.World:FindBoss("Bramwell"):GetAttribute("Position"),z)then
self:AttuneGate(q)
end
elseif s:InLower()then
if not y or x and t and not v and w>j then
self:SetStatus("Going back up for Vorgath")
s:GoUp(z)
return
end
local B=r.World:FindBoss("Bramwell"):GetAttribute("Position")
self:SetStatus(v and"Heading to Bramwell"or("Bramwell respawns in %ds"):format(w))
s:Walk(v and B or B+Vector3.new(0,0,78),z)
elseif not A and x and(t or not y)then
self:SetStatus(t and"Heading to Vorgath"or("Vorgath respawns in %ds"):format(u))
s:Walk(r.World:FindBoss("Vorgath"):GetAttribute("Position"),z)
else
self:SetStatus("Heading to the lower halls")
local B=s:GoDown(z)
if B or z()then
self:Door(B,q)
end
end
end
function f:ReachGate(q)
local r=self.App
local s=r.Tower:Map()
local t=s and s:FindFirstChild("WorldGateBeacon",true)
local u=r.World:FindBoss(self.FinalBoss):GetAttribute("Position")
return t~=nil and r.Mover:MoveTo(u,q)
and r.Mover:MoveTo(t:GetPivot().Position+Vector3.new(0,0,14),q)
end
function f:FinalBossBeaten()
return self.App.Data:Value(false,"Defeated",self.FinalBoss)==true
end
function f:CanAttune()
return self.Settings.AttuneGate and self.GateTries<n
and not self.App.Travel:Attuned(self.WorldGate)
and self:FinalBossBeaten()
end
function f:AttuneGate(q)
local r=self.App
self:SetStatus("Attuning the World Gate")
self.GateTries+=1
if not self:ReachGate(q)then
self.GateMessage="could not reach it"
return
end
task.wait(0.5)
local s=r.Game:Request("Beacons",{Action="Attune",Id=self.WorldGate})
if s.ok then
self.GateMessage=nil
r.Quest.Visitor:WaitScene(q)
else
self.GateTries=n
self.GateMessage=tostring(s.message or"refused by the server")
end
end
return f
end
a["Features/AutoDungeon"]=function()
local d=c("Features/AutoFarm")
local e=c("Features/Feature")
local f=setmetatable({Name="Auto Dungeon",Priority=1.2},{__index=d})
f.__index=f
local g=45
local h=120
f.Bosses={"Anubis","MinotaurWarlord","Overlord"}
f.Enemies={"GoldenBeetle","MinotaurAxe","MinotaurHammer","Pallbearer","CellJailer"}
f.EnemyLabel="Fight while bosses are down"
function f.new(i,j)
return e.init(f,i,j)
end
function f:Wanted()
local j=table.clone(self.Settings.Bosses)
table.move(self.Settings.Enemies,1,#self.Settings.Enemies,#j+1,j)
return j
end
function f:Pool()
local j,k=self.App.World,self.App.Tower
local l=k:DungeonAt(j:Origin())
if l~=self.Visit then
self.Visit,self.Done=l,{}
end
if l==self.Goal then
self.Goal=nil
end
local m,n,o={},{},{}
for _,q in self.Settings.Bosses do
local r=j:Areas(q)[1]
if r and l and k:DungeonAt(r)==l then
table.insert(n,q)
if not self.Done[q]then
table.insert(m,q)
end
elseif r and(not self.Goal or k:DungeonAt(r)==self.Goal)then
table.insert(o,q)
end
end
if#o==0 then
self.Goal=nil
end
if#m>0 then
return m
elseif#o>0 then
return o
end
self.Done={}
return n
end
function f:Targets()
local j,k=self.App.World,self.App.Tower
local l=self:Pool()
local m,n,o={},nil,self.Goal and h or g
local p,q=nil,math.huge
for _,s in l do
local t,u=j:BossReady(s)
local v=j:Areas(s)[1]
if t then
m[s]=k:DungeonAt(v)
if j:Distance(v)<q then
p,q=m[s],j:Distance(v)
end
elseif u<=o then
n,o=s,u
end
end
if p then
for r,s in m do
m[r]=s==p or nil
end
self.Goal=p~=self.Visit and p or nil
return m
elseif n then
return{[n]=true}
end
local r={}
for _,t in self.Settings.Enemies do
if j:CanReach(t)then
r[t]=true
end
end
if next(r)then
return r
end
return nil,"Waiting for the next boss"
end
function f:OnStart()
self.Count,self.Visit,self.Goal,self.Done=0,nil,nil,{}
end
function f:OnKill(j)
self.Done[j]=true
end
function f:Counts(j)
return table.find(self.Settings.Bosses,j)~=nil
end
function f:BossStatus()
local j={}
for _,l in self.Bosses do
local m,n=self.App.World:BossReady(l)
table.insert(j,("%s: %s"):format(l,m and"alive"or("respawns in %ds"):format(n)))
end
return table.concat(j,"  |  ").."\n"..self.App.Tower:Summary()
end
return f
end
a["Features/AutoSanctuary"]=function()
local d=c("Features/AutoTower")
local e=c("Core/Sanctuary")
local f=c("Core/World")
local g=setmetatable({},{__index=d})
g.__index=g
g.Floor=2
g.Bosses={"Glacius","Vaelrime"}
g.Enemies={"RimeblightWeaver","Frostshade"}
g.FinalBoss="Vaelrime"
g.WorldGate="WorldGate2"
local h=3
local i=60
function g.new(j,k)
return d.init(g,j,k)
end
function g:MustBreakSeal()
return self:Wants("Vaelrime")and self.App.Tower:Sealed()
end
function g:IsTarget(k)
if d.IsTarget(self,k)then
return true
end
return self:MustBreakSeal()and self.App.Tower:PlatformAt(k:GetPivot().Position)==h
end
function g:HasTarget(k)
for _,m in workspace.Alive.Mobs:GetChildren()do
if f.IsAlive(m)and self:IsTarget(m)and not self.App.World:IsIgnored(m)
and self.App.Tower:PlatformAt(m.HumanoidRootPart.Position)==k then
return true
end
end
return false
end
function g:WorthGoingDown()
local k=self.App.World
if not self:Wants("Glacius")or not k:BossReady("Glacius")then
return false
end
local l,m=k:BossReady("Vaelrime")
return not self:Wants("Vaelrime")or not l and m>i
end
function g:Destination()
local k=self.App
local l,m=k.Tower,k.World:Origin().Y
for n=1,h do
local o=l:Center(n).Y>m-10
local p=n==h and(self:MustBreakSeal()or self:WorthGoingDown())
if(o or p)and self:HasTarget(n)then
return n,false
end
end
if self:Wants("Vaelrime")and not l:Sealed()then
return e.Summit,not k.World:BossReady("Vaelrime")
end
return h,true
end
function g:Travel(k)
local l=self.App
if l.Loot:HasChest()then
l.Loot:OpenChests(k)
return
elseif not l.Tower:Route()then
self:SetStatus("Loading the Frozen Sanctuary")
task.wait(1)
return
end
if self:CanAttune()and not l.Tower:Sealed()then
self:AttuneGate(k)
return
end
local m,n=self:Destination()
local o=m==e.Summit and"Vaelrime"or"Glacius"
if n then
local _,q=l.World:BossReady(o)
self:SetStatus("%s respawns in %ds",o,q)
elseif m<h then
self:SetStatus("Heading to platform %d",m)
else
self:SetStatus("Heading to %s",o)
end
l.Tower:GoToPlatform(m,function()
return k()and not self:NearbyEnemy()and not l.Loot:HasChest()
end,n)
if n then
task.wait(0.5)
end
end
function g:ReachGate(k)
local l,m=self.App.Tower,self.App.Mover
local n,o,p=l:Anchor("WorldGate"),l:Anchor("SummitExit"),l:Center(e.Summit)
local q=l:Route()
if not n or not o or not p or not q then
return false
end
local r=((p-n)*Vector3.new(1,0,1)).Unit
return l:Climb(q.Landings[e.Summit],k)
and m:MoveTo(o,k)
and m:MoveTo(n+r*14,k)
end
return g
end
a["Features/AutoWorldBoss"]=function()
local d=c("Features/Feature")
local e=c("Core/World")
local f=d.extend("Auto World Boss",1.3)
local g={[1]="FireKing",[2]="Skaldris",[3]="Duneworm"}
local h=90
local i=60
function f.new(j,k)
local self=d.init(f,j,k)
self.Boss=g[workspace:GetAttribute("Floor")or 1]
self.Title=self.Boss and(j.Game:MobData(self.Boss)or{}).displayName or self.Boss
self.Damage,self.Required=0,0
self.Unhook=j.Game:OnEffect(function(m)
if typeof(m)=="table"and self.Boss then
self:OnEffect(m)
end
end)
return self
end
function f:OnEffect(k)
if k.Request=="WorldBossPreload"and k.Boss==self.Boss and typeof(k.Position)=="Vector3"then
self.Announced={Position=k.Position,At=os.clock()}
self.Damage,self.Required=0,0
elseif k.Request=="Contribution"and k.Name==self.Boss then
self.Damage=tonumber(k.Damage)or 0
self.Required=tonumber(k.Required)or 0
end
end
function f:Credited()
return self.Required>0 and self.Damage>=self.Required
end
function f:Find()
for _,l in workspace.Alive.Mobs:GetChildren()do
if l:GetAttribute("MobType")==self.Boss and e.IsAlive(l)then
return l
end
end
return nil
end
function f:NextRoll()
local k=workspace:GetAttribute("WorldBossNextRoll")
local l=typeof(k)=="number"and math.max(math.ceil(k-self.App.Game:Now()),0)
return l and("%d:%02d"):format(l//60,l%60)or"unknown"
end
function f:Progress()
if self.Required<=0 then
return self.Title
end
return("%s, reward damage %d/%d"):format(self.Title,self.Damage,self.Required)
end
function f:Step(k)
if not self.Boss then
self:Stop("No supported world boss on this floor")
return
end
local l=self.App.Data:Level()
local m=math.max(self.Settings.MinLevel,(self.App.Game:MobData(self.Boss)or{}).minHuntLevel or 0)
if l<m then
self:SetStatus("Waiting for level %d (now %d)",m,l)
return 5
end
local n=self:Find()
if n~=self.Target then
if n and self.Target then
self.Damage,self.Required=0,0
end
self.Target=n or self.Target
end
local o=self.Announced
if not n and(not o or os.clock()-o.At>h)then
self:SetStatus("%s is not here. Next spawn roll in %s",self.Title,self:NextRoll())
return 2
elseif n and n:GetAttribute("Asleep")then
self:SetStatus("%s is here but asleep. Joining when it wakes",self.Title)
return 1
elseif n and self.App.World:IsIgnored(n)then
self:SetStatus("Could not damage %s, retrying soon",self.Title)
return 2
elseif self.Settings.LeaveWhenCredited and self:Credited()then
self:SetStatus("Reward secured: %s",self:Progress())
return 2
elseif not self:TakeBody(k)then
return
end
k=self:UntilChest(k)
if n then
self:Fight(n,self:Progress(),function()
return k()and not(self.Settings.LeaveWhenCredited and self:Credited())
end)
elseif self:ReadyToFight(k)then
self:SetStatus("Heading to %s",self.Title)
self.App.Travel:GoTo(o.Position,i,function()
return k()and not self:Find()
end)
end
return 0.1
end
function f:Destroy()
self.Unhook()
end
return f
end
a["Combat/KrampusZones"]=function()
local d=game:GetService("ReplicatedStorage")
local e={}
e.__index=e
local f=1.8
local g=0.8
local h=0.2
local i=15.6
local j=0.25
local k=0.45
local l=1.6
local m=Vector3.new(1,0,1)
local n={0,25,-25,50,-50,80,-80,110,-110,145,-145,180}
local o=110
local p={0,14,28,42,60}
local q=12
local r=1.5
function e.new(s)
local self=setmetatable({Game=s,Dodges=0,Parries=0,ParryUntil= -math.huge,CanParry=nil},e)
local u=d:FindFirstChild("WinterKingFX")
self.Boss=d:FindFirstChild("WinterKingBoss")
local v=u and u:FindFirstChild("Frost")
if v and self.Boss then
local w=s:Load(v)
local x=w.note
self.Frost,self.Original=w,x
w.note=function(y,...)
self.Effects=y
return x(y,...)
end
end
return self
end
local function s(t,u,v)
local w=(u-t[2])*m
local x=t[4]
if not x then
return w.Magnitude<=t[3]+v
end
local y=w:Dot(x)
local z=math.abs(w.X*x.Z-w.Z*x.X)
return y>= -v and y<=t[5]+v
and z<=t[6]+(t[7]-t[6])*math.clamp(y/t[5],0,1)+v
end
function e:Active()
local u=self.Effects
local v={}
if u and not u.closed then
for _,x in u.red do
if x[1]-g+h>u.t then
table.insert(v,x)
end
end
end
return v
end
local function t(u,v,w)
for _,y in u do
if s(y,v,f+(w or 0))then
return true
end
end
return false
end
function e:IsDangerous(v)
return t(self:Active(),v)
end
function e:ImpactIn(v)
return v[1]-g-self.Effects.t
end
function e:Parryable(v)
return math.max(v[3],v[6]or 0)<i
and(self:Covered(v)or self.CanParry~=nil and self.CanParry(math.max(self:ImpactIn(v)-j,0)))
end
function e:Covered(v)
return v[1]-g<=self.ParryUntil and self.ParryUntil-self.Effects.t<=k
end
function e:Threats()
local v={}
for _,x in self:Active()do
if not self:Parryable(x)then
table.insert(v,x)
end
end
return v
end
function e:TimeLeft(v)
local w=nil
for _,y in self:Threats()do
if s(y,v,f)then
w=math.min(w or math.huge,self:ImpactIn(y))
end
end
return w
end
function e:ShouldParry(v,w)
for _,y in self:Active()do
local z=self:ImpactIn(y)
if not self:Covered(y)and z>0 and z<=j+w
and s(y,v,f)and self:Parryable(y)then
self.ParryUntil=self.Effects.t+k
self.Parries+=1
return true
end
end
return false
end
function e:Facing(v)
local w=self.Boss and self.Boss:GetAttribute("Origin")
local x=(typeof(w)=="CFrame"and w or v.CFrame).LookVector*m
return x.Magnitude>0.05 and x.Unit or Vector3.zAxis
end
function e:Spot(v,w,x)
local y=self:Threats()
local z,A=v.Position,-self:Facing(v)
local function B(C,D)
local E,F=math.cos(math.rad(C)),math.sin(math.rad(C))
return z+Vector3.new(A.X*E+A.Z*F,0,A.Z*E-A.X*F)*D
end
local C=B(0,w)
local D=Vector3.new(x.X,z.Y,x.Z)
local E=math.huge
local F=(D-z)*m
local G=F.Magnitude<0.1 or F.Unit:Dot(A)>=math.cos(math.rad(o))
if F.Magnitude<=w+1 and G and not t(y,D)then
C,E=D,0
end
for _,I in p do
for _,K in n do
local L=B(K,w+I)
local M=(L-D).Magnitude+I*r+(math.abs(K)>o and q or 0)
if M<E and not t(y,L,l)then
C,E=L,M
end
end
end
local H=t(y,D)
if H and not self.Dodging then
self.Dodges+=1
end
self.Dodging=H
return C
end
function e:Destroy()
if self.Frost then
self.Frost.note=self.Original
end
end
return e
end
a["Features/AutoKrampus"]=function()
local d=game:GetService("RunService")
local e=c("Features/Feature")
local f=c("Core/World")
local g=c("Combat/KrampusZones")
local h=e.extend("Auto Krampus",1.35)
h.Floor=100
h.Boss="WinterKing"
h.Shop="Candy"
local i=Vector3.new(-140,10.1,592)
local j=90
local k=148
local l=18
local m=10
local n=5
local o=60
function h.new(p,q)
local self=e.init(h,p,q)
self.Available=workspace:GetAttribute("Floor")==h.Floor
self.Damage,self.Required,self.Count,self.BuyAt=0,0,0,{}
self.Zones=self.Available and g.new(p.Game)or nil
if self.Available then
p.Mover.WalkWhen=function(s)
local t=s.Position-i
return self.Enabled and p.Body.Holder==self and s.Position.Y>m
and Vector3.new(t.X,0,t.Z).Magnitude<k
end
p.Mover.Walker.Urgent=function(s)
return self.Zones:TimeLeft(s.Position)
end
p.Mover.Walker.Focus=function(s)
local t=self:Find()
local u=t and t.HumanoidRootPart.Position
return u and Vector3.new(u.X-s.Position.X,0,u.Z-s.Position.Z).Magnitude<l and u or nil
end
self.Zones.CanParry=function(s)
local t=p.Game.Skills
return p.Threats.Enabled and p.CombatSettings.Mode~="Evade only"
and t.GetCooldown("Parry")<=s and p.Game:Call(t.CanAfford,"Parry")
end
self.Connection=d.Heartbeat:Connect(function()
self:Parry()
end)
end
self.Unhook=p.Game:OnEffect(function(s)
if typeof(s)=="table"and s.Request=="Contribution"and s.Name==h.Boss then
self.Damage,self.Required=tonumber(s.Damage)or 0,tonumber(s.Required)or 0
end
end)
return self
end
function h:Candys()
return self.App.Data:Value(0,"Currencies","Candys")
end
function h:Stock()
local q=self.App.Game.Merchant.Shops
local r=q and q[h.Shop]
return r and r.Stock or{}
end
function h:Owns(q)
local r=self.App.Data:Node("Inventory",q.Category)
for _,t in r and r:GetChildren()or{}do
local u=t:FindFirstChild("ItemId")
if t.Name==q.Item or u and u.Value==q.Item then
return true
end
end
return false
end
function h:ShopOptions()
local q={}
for _,s in self:Stock()do
table.insert(q,{
Value=s.Item,
Text=self.App.Game:DisplayName(s.Item)..(self:Owns(s)and"  (owned)"or""),
Detail=("%d Candys"):format(s.Price),
})
end
return q
end
function h:Wanted()
local q=nil
for _,s in self:Stock()do
if table.find(self.Settings.Buy,s.Item)and not self:Owns(s)
and(self.BuyAt[s.Item]or 0)<=os.clock()and(not q or s.Price<q.Price)then
q=s
end
end
return q
end
function h:Buy(q,r)
local s=self.App
local t=s.Game:DisplayName(q.Item)
self:SetStatus("Buying %s for %d Candys",t,q.Price)
local u=s.World:Merchant()
if not u or u.Shop~=h.Shop then
self.BuyAt[q.Item]=os.clock()+o
return
end
if s.Travel:GoTo(u.Position,n,r)then
task.wait(0.5)
local v=s.Game:Request("Merchant",{Action="Buy",Item=q.Item,Amount=1})
self.BuyAt[q.Item]=os.clock()+o
self.ShopNote=v.ok and("Bought "..t)or("%s: %s"):format(t,tostring(v.message or"refused"))
end
end
function h:Parry()
local q=self.App
local _,_,t=q.Game:Character()
if t and q.Mover:Walks()and self.Zones:ShouldParry(t.Position,q.Game.Player:GetNetworkPing())then
task.spawn(function()
q.Game:Call(q.Game.Skills.Cast,"Parry")
end)
end
end
function h:Find()
for _,r in workspace.Alive.Mobs:GetChildren()do
if r:GetAttribute("MobType")==h.Boss and f.IsAlive(r)then
return r
end
end
return nil
end
function h:Label()
local q=("Krampus, %d rewards"):format(self.Count)
return self.Required>0 and("%s, reward damage %d/%d"):format(q,self.Damage,self.Required)or q
end
function h:OnStart()
self.Count=0
self.LastCandys=self:Candys()
end
function h:CountRewards()
local q=self:Candys()
if q>(self.LastCandys or q)then
self.Count+=1
self.Damage,self.Required=0,0
end
self.LastCandys=q
end
function h:Step(q)
if not self.Available then
self:Stop("Go to Christmas Town first (game menu > Travel)")
return
end
self:CountRewards()
if self.Settings.KillLimit>0 and self.Count>=self.Settings.KillLimit then
self:Stop(("Done: %d rewards"):format(self.Count))
return
elseif not self:TakeBody(q)then
return
end
q=self:UntilChest(q)
local r=self:Find()
local s=not r and self:Wanted()
if s and self:Candys()>=s.Price then
self:Buy(s,q)
elseif not self:ReadyToFight(q)then
return 0.1
elseif r then
self:Fight(r,self:Label(),q,function(t,u,v)
return self.Zones:Spot(t,u,v)
end)
else
local t,u=self.App.World:BossReady(h.Boss)
self:SetStatus(t and"Waking Krampus"or"Krampus respawns in %ds",u)
if self.App.Mover:DistanceTo(i)>j+15 then
self.App.Travel:GoTo(i,j,function()
return q()and not self:Find()
end)
elseif t then
self.App.Travel:GoTo(i,j/2,function()
return q()and not self:Find()
end)
end
return 0.5
end
return 0.1
end
function h:Summary()
if not self.Available then
return"The Christmas event is on its own floor.\nTravel to Christmas Town in the game menu, then run the script there."
end
local q=self.Zones.Boss
local r,s=self.App.World:BossReady(h.Boss)
local t=q and q:GetAttribute("MaxHealth")or 0
local u="asleep, wakes when someone comes close"
if not r then
u=("respawns in %ds"):format(s)
elseif q and q:GetAttribute("State")=="Fight"and t>0 then
u=("fighting, HP %d%%"):format(math.ceil((q:GetAttribute("Health")or 0)/t*100))
end
return("Krampus Lv 150: %s\nCandys: %d  |  Rewards: %d  |  Dodged: %d  |  Parried: %d  |  Dashes: %d%s"):format(
u,self:Candys(),self.Count,self.Zones.Dodges,self.Zones.Parries,self.App.Mover.Walker.Dashes,self.ShopNote and"\nShop: "..self.ShopNote or"")
end
function h:Destroy()
self.Unhook()
if self.Zones then
self.Connection:Disconnect()
self.Zones:Destroy()
end
end
return h
end
a["Features/ForgeFeature"]=function()
local d=c("Features/Feature")
c("Features/AutoCraft")
local e=setmetatable({},{__index=d})
e.__index=e
function e.extend(f)
local g=setmetatable({},{__index=e})
g.__index=g
g.Name=f
g.Priority=3
return g
end
function e.WeaponOptions(f)
local g={}
for _,i in f.Data:Weapons()do
local j=(i.Equipped and" [equipped]"or"")..(i.Protected and" [protected]"or"")
table.insert(g,{
Value=i.Id,
Text=("%s +%d%s"):format(i.Name,i.Level,j),
Detail=("%s | Quality %.1f%% | Merge %d | Damage %.1f"):format(i.Rarity,i.Quality,i.Merge,i.Damage),
})
end
return g
end
function e:OnStart()
self.Count=0
self.PerWeapon={}
end
function e:SelectedWeapons()
local g={}
for _,i in self.Settings.Weapons do
local j=self.App.Data:WeaponById(i)
if j then
table.insert(g,j)
end
end
return g
end
function e:Step(g)
local h,i=self:Next()
if not h then
self:Stop(("%s (%d completed)"):format(i,self.Count))
return
end
if not self:TakeBody(g)or not self:GoToForge(g)then
return 0.5
end
self:SetStatus(i)
local j=self.App.Game:ForgeRequest(h)
if not j.ok then
self:Stop("Refused by server: "..tostring(j.message))
return
end
self.Count+=1
local k=h.Id or h.Base
self.PerWeapon[k]=(self.PerWeapon[k]or 0)+1
task.wait(self.App.Game.Upgrades.HoldSeconds)
end
return e
end
a["Features/AutoUpgrade"]=function()
local d=c("Features/ForgeFeature")
local e=d.extend("Auto Upgrade")
function e.new(f,g)
return d.init(e,f,g)
end
function e:Next()
local g,h=self.App,self.Settings
local i=g.Game.Upgrades
local j=self:SelectedWeapons()
if#j==0 then
return nil,"Select a weapon first"
end
local k="Done"
for _,m in j do
local n=self.PerWeapon[m.Id]or 0
if n<h.Attempts and m.Level<math.min(h.TargetLevel,i.MaxLevel)then
local o,p=i.Fee(m.Level,m.Rarity),i.Crystals[m.Rarity]
if g.Data:Material(p)<1 then
k="Missing "..g.Game:DisplayName(p)
elseif g.Data:Marks()-o<h.KeepMarks then
k="Not enough Marks (reserve reached)"
else
return{Action="Upgrade",Id=m.Id},
("%s +%d, attempt %d/%d, chance %d%%"):format(
m.Name,m.Level,n+1,h.Attempts,i.Chance(m.Level)*100)
end
end
end
return nil,k
end
return e
end
a["Features/AutoMerge"]=function()
local d=c("Features/ForgeFeature")
local e=d.extend("Auto Merge")
function e.new(f,g)
return d.init(e,f,g)
end
local function f(g,h)
local i=nil
for _,k in h do
if k.Id~=g.Id and k.ItemId==g.ItemId and k.Merge==g.Merge
and k.Admin==g.Admin and not k.Equipped and not k.Protected
and(not i or k.Damage<i.Damage)then
i=k
end
end
return i
end
function e:Next()
local h,i=self.App,self.Settings
local j=h.Game.Upgrades
if self.Count>=i.Times then
return nil,"Done"
elseif h.Game.Player:GetAttribute("MasterBlacksmith")~=true then
return nil,"Only the Dwarf race can merge"
elseif h.Data:Crowns()<j.MergeCrowns then
return nil,("Needs %d Crowns"):format(j.MergeCrowns)
elseif h.Data:Material("Moonstone")<j.MergeMoonstones then
return nil,"Needs Moonstone"
end
local k=self:SelectedWeapons()
if#k==0 then
return nil,"Select a base weapon first"
end
local l=h.Data:Weapons()
for _,n in k do
local o=n.Merge<math.min(i.TargetMerge,j.MaxMerge)and f(n,l)
if o then
return{Action="Merge",Base=n.Id,Other=o.Id},
("Merge %s (%d/%d)"):format(n.Name,self.Count+1,i.Times)
end
end
return nil,"No matching weapon to merge"
end
return e
end
a["Features/AutoDismantle"]=function()
local d=c("Features/ForgeFeature")
local e=d.extend("Auto Dismantle")
function e.new(f,g)
return d.init(e,f,g)
end
function e:Matches(g)
local h=self.Settings
if g.Equipped or g.Protected or not self.App.Game.Upgrades.Crystals[g.Rarity]then
return false
end
if table.find(h.Weapons,g.Id)then
return true
end
return table.find(h.Rarities,g.Rarity)~=nil
and g.Quality<=h.MaxQuality
and g.Level<=h.MaxLevel
and g.Merge==0
end
function e:Targets()
local g={}
for _,i in self.App.Data:Weapons()do
if self:Matches(i)then
table.insert(g,i)
end
end
return g
end
function e:Preview()
local g={}
for _,i in self:Targets()do
table.insert(g,("%s +%d (%.0f%%)"):format(i.Name,i.Level,i.Quality))
end
return#g==0 and"No matching weapon"or("%d weapons: %s"):format(#g,table.concat(g,", "))
end
function e:Next()
local g,h=self.App,self.Settings
if self.Count>=h.Times then
return nil,"Done"
end
local i=self:Targets()
local j=i[#i]
if not j then
return nil,"No matching weapon"
elseif g.Data:Marks()-g.Game.Upgrades.DismantleMarks<h.KeepMarks then
return nil,("Not enough Marks (cost %d)"):format(g.Game.Upgrades.DismantleMarks)
end
return{Action="Dismantle",Id=j.Id},
("Dismantle %s (%d/%d)"):format(j.Name,self.Count+1,h.Times)
end
return e
end
a["Features/AutoReroll"]=function()
local d=c("Features/ForgeFeature")
local e=d.extend("Auto Reroll")
function e.new(f,g)
return d.init(e,f,g)
end
function e:Next()
local g,h=self.App,self.Settings
local i=self:SelectedWeapons()
if#i==0 then
return nil,"Select a weapon first"
end
local j="Done"
for _,l in i do
local m=self.PerWeapon[l.Id]or 0
if l.Quality<h.TargetQuality and m<h.Attempts then
local n,o,p=g.Game.Upgrades.RerollCost(l.Rarity)
if g.Data:Crowns()-n<h.KeepCrowns then
j=("Not enough Crowns (cost %d)"):format(n)
elseif o and g.Data:Material(o)<p then
j=("Needs %d %s"):format(p,g.Game:DisplayName(o))
else
return{Action="Reroll",Id=l.Id},
("%s %.1f%% -> target %d%%, attempt %d/%d"):format(
l.Name,l.Quality,h.TargetQuality,m+1,h.Attempts)
end
end
end
return nil,j
end
return e
end
a["Features/AutoSpin"]=function()
local d=game:GetService("ReplicatedStorage")
local e=c("Features/Feature")
local f=e.extend("Auto Spin",5)
f.Kinds={"Race","Lineage","Blessing"}
f.Rarities={"Legendary","Divine","Secret","Epic","Rare"}
local g={Race="Races",Lineage="Lineages",Blessing="Blessings"}
local h={Common=1,Uncommon=2,Rare=3,Epic=4,Legendary=5,Mythic=6,Divine=7,Secret=8,["Sacred Treasure"]=8}
local i=9
local j=h.Legendary
local k=0.05
local l=0.5
local m=3
local n=1
local o=5
local p=5
local q=12
function f.new(r,s)
local self=e.init(f,r,s)
self.Tables,self.History,self.Spins={},{},0
for u,v in g do
self.Tables[u]=r.Game:Load(d.Modules.Data[v])
end
return self
end
local function r(s,t)
return t and(t.Name or t.DisplayName)or s
end
local function s(t)
return t and h[t.Rarity]or i
end
function f:Current(u)
local v=self.App.Data:Node(u)
local w=v and v.Value or""
return w,self.Tables[u].Definitions[w]
end
function f:Label(u,v)
local w=self.Tables[u].Definitions[v]
return v==""and"none"or("%s (%s)"):format(r(v,w),w and w.Rarity or"?")
end
function f:Left(u)
local v=self.App.Data:Node(u.."Rolls")
return(v and tonumber(v.Value)or 0)+(tonumber(self.App.Game.Player:GetAttribute("AccountSpins_"..u))or 0)
end
function f:Budget(u)
local v=self:Left(u)
return math.min(self.Known and self.Known[u]or v,v)
end
function f:Options(u)
local v,w={},0
for _,y in self.Tables[u].Definitions do
w+=y.Weight or 0
end
for x,y in self.Tables[u].Definitions do
if(y.Weight or 0)>0 then
table.insert(v,{
Value=x,Rank=s(y),
Text=("%s  (%s, %.2g%%)"):format(r(x,y),y.Rarity,y.Weight/w*100),
})
end
end
table.sort(v,function(x,y)
if x.Rank~=y.Rank then
return x.Rank>y.Rank
end
return x.Text<y.Text
end)
return v
end
function f:Targets(u)
local v,w=self.Settings[u],h[self.Settings.Rarity]
local x,y={},0
for z,A in self.Tables[u].Definitions do
local B=s(A)
local C=B>=w
if#v>0 then
C=table.find(v,z)~=nil
end
if C and(A.Weight or 0)>0 then
x[z]=true
y=math.max(y,B)
end
end
return x,y
end
function f:Finished(u)
local v,w=self:Targets(u)
local x,y=self:Current(u)
if not next(v)then
return"nothing matches the target"
elseif v[x]then
return"target reached, "..self:Label(u,x)
elseif x~=""and s(y)>=j then
if not table.find(self.Settings.Replace,u)then
return"kept "..self:Label(u,x)..", replacing it is not allowed"
elseif s(y)>w then
return"kept "..self:Label(u,x)..", rarer than the target"
end
end
if self:Budget(u)<=self.Settings.KeepSpins then
return"no spins left to use, still "..self:Label(u,x)
end
return nil
end
function f:OnStart()
self.History,self.Spins,self.Failures,self.Known={},0,0,{}
end
local function t(u)
local v=os.clock()+o
while not u()and os.clock()<v do
task.wait(0.05)
end
return u()
end
function f:Ask(v,w,x)
local y,z=nil,nil
task.spawn(function()
y=self.App.Game:Request("Creator",w)
end)
while not y do
if self:Left(v)<x then
z=z or os.clock()
if os.clock()-z>n then
return nil
end
end
task.wait()
end
return y
end
function f:Spin(v)
local w,x=self:Current(v)
local y,z=self:Budget(v),self:Left(v)
self:SetStatus("Spinning %s, %d left, now %s",v:lower(),z,self:Label(v,w))
local A=self:Ask(v,{
Action="Roll"..v,
Confirmed=w~=""and s(x)>=j,
},z)
if A and not A.ok and self:Left(v)>=z then
self.Failures+=1
local B=tostring(A.message or"The server refused the spin")
self:SetStatus("%s, trying again (%d/%d)",B,self.Failures,p)
return self.Failures>=p and B or nil,l*self.Failures
end
self.Known[v]=y-1
local B=A and A.ok and A[v:lower()]
if B and not t(function()
return self:Current(v)==B
end)then
return"the game data did not update after a spin, check your "..v:lower().." before going on"
end
self.Failures=0
self.Spins+=1
table.insert(self.History,1,self:Label(v,(self:Current(v))))
self.History[q+1]=nil
return nil,k
end
function f:Recount(v,w)
local x=self.Settings.KeepSpins
if not self.Known[v]or self.Known[v]>x or self:Left(v)<=x then
return
end
self:SetStatus("Checking new %s spins...",v:lower())
local y=os.clock()+m
while w()and os.clock()<y do
task.wait(0.1)
end
self.Known[v]=nil
end
function f:Step(v)
if self.App.Game.Player:GetAttribute("InCreator")~=true then
self:Stop("Open Customize in the main menu first, spins only work there")
return
elseif#self.Settings.Kinds==0 then
self:Stop("Choose what to spin first")
return
end
local w={}
for _,y in f.Kinds do
if table.find(self.Settings.Kinds,y)then
self:Recount(y,v)
if not v()then
return
end
local z=self:Finished(y)
if not z then
local A,B=self:Spin(y)
if A then
self:Stop(("%s: %s"):format(y,A))
end
return B
end
table.insert(w,("%s: %s"):format(y,z))
end
end
self:Stop("Done. "..table.concat(w," | "))
end
function f:Summary()
local v={}
for _,x in f.Kinds do
local y={("%s: %s, %d spins"):format(x,self:Label(x,(self:Current(x))),self:Left(x))}
for _,A in{{"Legendary","Pity"},{"Divine","DivinePity"}}do
local B,C=self.Tables[x][A[2]],self.App.Data:Node(x..A[2])
if B and C then
table.insert(y,("%s within %d"):format(A[1],math.max(1,B-math.floor(C.Value))))
end
end
table.insert(v,table.concat(y,", "))
end
if self.Spins>0 then
table.insert(v,("This run: %d spins. Latest: %s"):format(self.Spins,table.concat(self.History,", ")))
end
return table.concat(v,"\n")
end
return f
end
a["UI/Theme"]=function()
return{
Background=Color3.fromRGB(19,19,26),
Sidebar=Color3.fromRGB(24,24,33),
Row=Color3.fromRGB(32,32,43),
Field=Color3.fromRGB(46,46,61),
Stroke=Color3.fromRGB(48,48,64),
Text=Color3.fromRGB(238,238,245),
Muted=Color3.fromRGB(150,150,170),
Accent=Color3.fromRGB(138,43,226),
Danger=Color3.fromRGB(214,64,84),
Yellow=Color3.fromRGB(250,190,50),
Green=Color3.fromRGB(60,200,90),
Red=Color3.fromRGB(240,80,75),
Size=Vector2.new(620,400),
LargeSize=Vector2.new(760,520),
Header=40,
SidebarWidth=142,
RowHeight=36,
FloatingSize=46,
Icons={
Logo="rbxassetid://10734975692",
Quest="rbxassetid://10734943448",
Tower="rbxassetid://10709818626",
Farm="rbxassetid://10709818534",
Event="rbxassetid://10723396402",
Combat="rbxassetid://10734975486",
Equip="rbxassetid://10734951847",
Craft="rbxassetid://10723405360",
Upgrade="rbxassetid://10709768939",
Merge="rbxassetid://10734909540",
Dismantle="rbxassetid://10747362241",
Reroll="rbxassetid://10734933222",
Spin="rbxassetid://10734933222",
Codes="rbxassetid://10734943448",
Performance="rbxassetid://10709768939",
Session="rbxassetid://10734950309",
Chevron="rbxassetid://10709790948",
},
}
end
a["UI/Window"]=function()
local d=game:GetService("UserInputService")
local e=game:GetService("TweenService")
local f=game:GetService("Players")
local g=c("UI/Theme")
local h={}
h.__index=h
local i=Enum.KeyCode.RightShift
local j=120
local k=d.TouchEnabled
local l=8
local m=8
local n=TweenInfo.new(0.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
local function o(p,q,r)
local s=Instance.new(p)
for t,u in q do
s[t]=u
end
s.Parent=r
return s
end
local function p(q,r)
e:Create(q,n,r):Play()
end
local function q(r,s)
o("UICorner",{CornerRadius=UDim.new(0,s)},r)
end
local function r(s,t)
for u,v in t do
s[u]=v
end
return s
end
local function s(t,u,v)
local w=o("Frame",r({BorderSizePixel=0},t),u)
if v then
q(w,v)
end
return w
end
local function t(u,v)
return o("TextLabel",r({
BackgroundTransparency=1,
Font=Enum.Font.GothamMedium,
TextColor3=g.Text,
TextSize=13,
TextXAlignment=Enum.TextXAlignment.Left,
},u),v)
end
local function u(v,w,x)
return o("ImageLabel",r({BackgroundTransparency=1,Image=v,ImageColor3=g.Text},w),x)
end
local function v(w,x,y)
local z=o("TextButton",r({
BorderSizePixel=0,
AutoButtonColor=false,
BackgroundColor3=g.Accent,
Font=Enum.Font.GothamMedium,
TextColor3=g.Text,
TextSize=12,
Text="",
},w),x)
q(z,y or 6)
return z
end
local function w(x,y)
return v(r({BackgroundTransparency=1},x),y)
end
local function x(y,z)
return o("ScrollingFrame",r({
BackgroundTransparency=1,
BorderSizePixel=0,
ScrollBarThickness=3,
ScrollBarImageColor3=g.Accent,
CanvasSize=UDim2.new(),
AutomaticCanvasSize=Enum.AutomaticSize.Y,
},y),z)
end
local function y(z,A)
o("UIListLayout",{Padding=UDim.new(0,A),SortOrder=Enum.SortOrder.LayoutOrder},z)
end
local function z(A)
return A.UserInputType==Enum.UserInputType.MouseButton1 or A.UserInputType==Enum.UserInputType.Touch
end
function h.new(A,B,C)
local self=setmetatable({},h)
self.Connections,self.Pages,self.Statuses,self.Order={},{},{},0
self.OnEdited=C
self.Drag=nil
self.Large,self.Minimized=false,false
self.Screen=o("ScreenGui",{
Name="AscendiaOnlineGui",
ResetOnSpawn=false,
DisplayOrder=1000,
ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
},gethui and gethui()or f.LocalPlayer.PlayerGui)
self.Frame=s({
BackgroundColor3=g.Background,
ClipsDescendants=true,
Active=true,
},self.Screen,10)
self.Scale=o("UIScale",{},self.Frame)
o("UIStroke",{Color=g.Stroke},self.Frame)
self:BuildHeader(A,B)
self:BuildSidebar()
if k then
self:BuildFloatingButton()
end
self.Frame.Size=self:Fit()
local E,F=self:View(),self.Frame.Size
self:Place(math.max((E.X-F.X.Offset*self.Scale.Scale)/2,self:LeftMargin()),(E.Y-F.Y.Offset*self.Scale.Scale)/2)
self:Connect(self.Screen:GetPropertyChangedSignal("AbsoluteSize"),function()
self:Resize()
end)
self:Connect(d.InputChanged,function(G)
local H=self.Drag
if H and(G==H.Press or not H.Touch and G.UserInputType==Enum.UserInputType.MouseMovement)then
H.Move(G.Position)
end
end)
self:Connect(d.InputEnded,function(G)
local H=self.Drag
if H and(G==H.Press or not H.Touch and G.UserInputType==Enum.UserInputType.MouseButton1)then
self.Drag=nil
if H.Done then
H.Done()
end
end
end)
self:Connect(d.InputBegan,function(G,H)
if G.KeyCode==i and not H then
self:ToggleVisible()
end
end)
return self
end
function h:Connect(B,C)
table.insert(self.Connections,B:Connect(C))
end
function h:ToggleVisible()
self.Frame.Visible=not self.Frame.Visible
end
function h:View()
local B=self.Screen.AbsoluteSize
return B.X>0 and B or workspace.CurrentCamera.ViewportSize
end
function h:LeftMargin()
local B=self:View()
return k and B.X>B.Y and g.FloatingSize+l*2 or l
end
function h:Fit()
local B,C=self:View(),self.Large and g.LargeSize or g.Size
local D=math.clamp((B.X-self:LeftMargin()-l)/C.X,0.5,1)
self.Scale.Scale=D
local E=math.min(C.Y,(B.Y-l*2)/D)
return UDim2.fromOffset(C.X,self.Minimized and g.Header or E)
end
function h:Place(B,C)
local D,E=self:View(),self.Frame.Size.X.Offset*self.Scale.Scale
self.Frame.Position=UDim2.fromOffset(
math.clamp(B,120-E,math.max(D.X-120,0)),
math.clamp(C,0,math.max(D.Y-g.Header,0)))
end
function h:Resize()
local B=self:Fit()
p(self.Frame,{Size=B})
local C,D,E=self:View(),self.Scale.Scale,self.Frame.Position
self.Frame.Position=UDim2.fromOffset(
math.max(math.min(E.X.Offset,C.X-l-B.X.Offset*D),0),
math.max(math.min(E.Y.Offset,C.Y-l-B.Y.Offset*D),0))
if self.Floating then
self:PlaceFloating(self.Floating.Position.X.Offset,self.Floating.Position.Y.Offset)
end
end
function h:BeginDrag(B,C,D)
if not self.Drag then
self.Drag={Press=B,Touch=B.UserInputType==Enum.UserInputType.Touch,Move=C,Done=D}
end
end
function h:PlaceFloating(B,C)
local D,E=self:View(),g.FloatingSize
self.Floating.Position=UDim2.fromOffset(
math.clamp(B,0,math.max(D.X-E,0)),math.clamp(C,0,math.max(D.Y-E,0)))
end
function h:BuildFloatingButton()
local B=g.FloatingSize
self.Floating=v({Size=UDim2.fromOffset(B,B),ZIndex=2},self.Screen,B/2)
o("UIStroke",{Color=g.Text,Transparency=0.6,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},self.Floating)
u(g.Icons.Logo,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(22,22)},self.Floating)
local C=self:View()
self:PlaceFloating(l,C.Y*(C.X>C.Y and 0.3 or 0.15))
self:Connect(self.Floating.InputBegan,function(D)
if not z(D)then
return
end
local E,F,G=D.Position,self.Floating.Position,false
self:BeginDrag(D,function(H)
local I=H-E
G=G or I.Magnitude>m
if G then
self:PlaceFloating(F.X.Offset+I.X,F.Y.Offset+I.Y)
end
end,function()
if not G then
self:ToggleVisible()
end
end)
end)
end
function h:BuildHeader(B,C)
local D=s({Size=UDim2.new(1,0,0,g.Header),BackgroundTransparency=1,Active=true},self.Frame)
u(g.Icons.Logo,{Position=UDim2.fromOffset(14,11),Size=UDim2.fromOffset(18,18)},D)
t({Text=B,Font=Enum.Font.GothamBold,TextSize=15,Position=UDim2.fromOffset(42,0),Size=UDim2.new(1,-140,1,0)},D)
local E=k and 40 or 22
local function F(G,H,I)
local J=w({Position=UDim2.new(1,-8-G*E,0,0),Size=UDim2.new(0,E,1,0)},D)
s({AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(14,14),BackgroundColor3=H},J,7)
self:Connect(J.Activated,I)
end
F(3,g.Yellow,function()
self.Minimized=not self.Minimized
self:Resize()
end)
F(2,g.Green,function()
self.Large,self.Minimized=not self.Large,false
self:Resize()
end)
F(1,g.Red,C)
self:Connect(D.InputBegan,function(G)
if z(G)then
local H,I=G.Position,self.Frame.Position
self:BeginDrag(G,function(J)
local K=J-H
self:Place(I.X.Offset+K.X,I.Y.Offset+K.Y)
end)
end
end)
end
function h:BuildSidebar()
local B=s({
Position=UDim2.fromOffset(8,g.Header),
Size=UDim2.new(0,g.SidebarWidth,1,-(g.Header+8)),
BackgroundColor3=g.Sidebar,
},self.Frame,8)
self.Tabs=x({Position=UDim2.fromOffset(6,6),Size=UDim2.new(1,-12,1,-42),ScrollBarThickness=0},B)
y(self.Tabs,4)
t({
Text=k and"Tap round button"or"Right Shift to hide",TextSize=10,TextColor3=g.Muted,TextXAlignment=Enum.TextXAlignment.Center,
BackgroundTransparency=0,BackgroundColor3=g.Row,Position=UDim2.new(0,6,1,-30),Size=UDim2.new(1,-12,0,24),
},B)
end
function h:Page(B)
local C=x({
Position=UDim2.fromOffset(g.SidebarWidth+18,g.Header),
Size=UDim2.new(1,-(g.SidebarWidth+24),1,-(g.Header+8)),
Visible=false,
},self.Frame)
y(C,6)
o("UIPadding",{PaddingRight=UDim.new(0,8),PaddingBottom=UDim.new(0,4)},C)
local D=v({LayoutOrder=#self.Pages,BackgroundColor3=g.Accent,BackgroundTransparency=1,Size=UDim2.new(1,0,0,k and 36 or 30)},self.Tabs,7)
local E=u(g.Icons[B]or"",{Position=UDim2.new(0,10,0.5,-8),Size=UDim2.fromOffset(16,16)},D)
local F=t({Text=B,Position=UDim2.fromOffset(34,0),Size=UDim2.new(1,-38,1,0)},D)
local G={Name=B,Page=C}
function G.Render(H)
C.Visible=H
p(D,{BackgroundTransparency=H and 0 or 1})
p(F,{TextColor3=H and g.Text or g.Muted})
p(E,{ImageColor3=H and g.Text or g.Muted})
end
table.insert(self.Pages,G)
self:Connect(D.Activated,function()
self:Show(B)
end)
self.Current=C
G.Render(#self.Pages==1)
self:Title(B)
end
function h:Show(B)
for _,D in self.Pages do
D.Render(D.Name==B)
end
end
function h:NextOrder()
self.Order+=1
return self.Order
end
function h:Row(B,C)
local D=s({
LayoutOrder=self:NextOrder(),
Size=UDim2.new(1,0,0,C or g.RowHeight),
BackgroundColor3=g.Row,
ClipsDescendants=true,
},self.Current,7)
t({
Text=B,TextTruncate=Enum.TextTruncate.AtEnd,
Position=UDim2.fromOffset(12,0),Size=UDim2.new(0.6,-12,0,g.RowHeight),
},D)
return D
end
function h:Title(B)
t({
Text=B,Font=Enum.Font.GothamBold,TextSize=14,
LayoutOrder=self:NextOrder(),Size=UDim2.new(1,0,0,26),
},self.Current)
end
function h:Status(B)
local C=t({
TextWrapped=true,Font=Enum.Font.Gotham,TextSize=12,TextColor3=g.Muted,Text="",
LayoutOrder=self:NextOrder(),Size=UDim2.new(1,0,0,16),AutomaticSize=Enum.AutomaticSize.Y,
},self.Current)
o("UIPadding",{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)},C)
table.insert(self.Statuses,{Label=C,Read=B})
end
function h:Refresh()
for _,C in self.Statuses do
C.Label.Text=C.Read()
end
end
function h:Switch(B,C,D)
local E=self:Row(B)
local F=v({Position=UDim2.new(1,-50,0.5,-10),Size=UDim2.fromOffset(38,20)},E,10)
local G=s({Size=UDim2.fromOffset(16,16),BackgroundColor3=Color3.new(1,1,1)},F,8)
local function H(I)
C=I
p(F,{BackgroundColor3=I and g.Accent or g.Field})
p(G,{Position=UDim2.fromOffset(I and 20 or 2,2)})
end
H(C)
self:Connect(w({Position=UDim2.new(1,-90,0,0),Size=UDim2.new(0,90,1,0)},E).Activated,function()
H(not C)
D(C)
end)
return H
end
function h:Toggle(B,C,D)
self:Switch(B,C[D],function(E)
C[D]=E
self.OnEdited()
end)
end
function h:Number(B,C,D,E,F)
local G=F-E<=j
local H=self:Row(B,G and(k and 58 or 50)or nil)
local I=o("TextBox",{
Position=UDim2.new(1,G and-62 or-112,0,k and 3 or 7),Size=UDim2.fromOffset(G and 50 or 100,k and 30 or 22),
BackgroundColor3=g.Field,BorderSizePixel=0,ClearTextOnFocus=false,
Font=Enum.Font.GothamMedium,TextColor3=g.Text,TextSize=12,Text="",
},H)
q(I,6)
local J,K
if G then
J=s({BackgroundColor3=g.Field,Position=UDim2.new(0,12,1,-13),Size=UDim2.new(1,-24,0,5)},H,3)
K=s({BackgroundColor3=g.Accent},J,3)
s({AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(1,0.5),Size=UDim2.fromOffset(11,11),BackgroundColor3=g.Accent},K,6)
end
local function L(M,N)
C[D]=math.clamp(math.floor(M+0.5),E,F)
I.Text=tostring(C[D])
if K then
K.Size=UDim2.fromScale((C[D]-E)/math.max(F-E,1),1)
end
if not N then
self.OnEdited()
end
end
L(C[D],true)
self:Connect(I.FocusLost,function()
L(tonumber(I.Text)or C[D])
end)
if not J then
return
end
local M=self.Current
local N=w({Position=UDim2.new(0,0,1,k and-25 or-20),Size=UDim2.new(1,0,0,k and 25 or 20)},H)
local function O(P)
local Q=math.clamp((P.X-J.AbsolutePosition.X)/J.AbsoluteSize.X,0,1)
L(E+Q*(F-E))
end
self:Connect(N.InputBegan,function(P)
if not z(P)then
return
elseif P.UserInputType~=Enum.UserInputType.Touch then
self:BeginDrag(P,O)
O(P.Position)
return
end
local Q,R=P.Position,nil
self:BeginDrag(P,function(S)
local T=S-Q
if not R and math.max(math.abs(T.X),math.abs(T.Y))>m then
R=math.abs(T.X)>math.abs(T.Y)and"slide"or"scroll"
M.ScrollingEnabled=R~="slide"
end
if R=="slide"then
O(S)
end
end,function()
M.ScrollingEnabled=true
end)
end)
end
function h:Button(B,C,D,E)
local F=self:Row(B)
local G=v({
Text=C,BackgroundColor3=E and g.Danger or g.Accent,
Position=UDim2.new(1,-92,0.5,-11),Size=UDim2.fromOffset(80,22),
},F)
self:Connect(w({Position=UDim2.new(1,-98,0,0),Size=UDim2.new(0,98,1,0)},F).Activated,D)
end
function h:Dropdown(B,C,D,E,F,G)
local H=self:Row(B)
local I=v({
BackgroundColor3=g.Field,Position=UDim2.new(0.6,0,0,7),Size=UDim2.new(0.4,-12,0,22),
},H)
local J=t({
TextSize=12,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=Enum.TextXAlignment.Center,
Position=UDim2.fromOffset(8,0),Size=UDim2.new(1,-30,1,0),
},I)
local K=u(g.Icons.Chevron,{ImageColor3=g.Muted,Position=UDim2.new(1,-20,0.5,-7),Size=UDim2.fromOffset(14,14)},I)
local L=x({Position=UDim2.fromOffset(10,40),Size=UDim2.new(1,-20,0,0),Visible=false},H)
y(L,3)
local function M(N)
if F then
return table.find(C[D],N)~=nil
end
return C[D]==N
end
local function N(O)
local P={}
for _,R in O do
if M(R.Value)then
table.insert(P,R.Text)
end
end
J.Text=#P==0 and(G or"None")or#P>2 and#P.." selected"or table.concat(P,", ")
end
local O=false
local function P(Q)
O=Q
L.Visible=O
p(K,{Rotation=O and 180 or 0})
for _,S in L:GetChildren()do
if S:IsA("TextButton")then
S:Destroy()
end
end
local R=E()
N(R)
if not O then
p(H,{Size=UDim2.new(1,0,0,g.RowHeight)})
return
end
local S=0
for T,U in R do
local V=U.Detail and 38 or k and 34 or 26
S+=V+3
local W=v({LayoutOrder=T,Size=UDim2.new(1,-8,0,V)},L)
t({
Text=U.Text,TextSize=12,TextTruncate=Enum.TextTruncate.AtEnd,
Position=UDim2.fromOffset(10,U.Detail and 4 or 0),Size=UDim2.new(1,-20,0,U.Detail and 16 or V),
},W)
if U.Detail then
t({
Text=U.Detail,TextSize=10,TextTransparency=0.35,TextTruncate=Enum.TextTruncate.AtEnd,
Position=UDim2.fromOffset(10,20),Size=UDim2.new(1,-20,0,14),
},W)
end
local function X()
W.BackgroundColor3=M(U.Value)and g.Accent or g.Field
end
X()
W.Activated:Connect(function()
if not F then
C[D]=U.Value
self.OnEdited()
P(false)
return
end
local Y=table.find(C[D],U.Value)
if Y then
table.remove(C[D],Y)
else
table.insert(C[D],U.Value)
end
X()
N(R)
self.OnEdited()
end)
end
local T=math.clamp(S,26,190)
L.Size=UDim2.new(1,-20,0,T)
p(H,{Size=UDim2.new(1,0,0,48+T)})
end
P(false)
local Q=w({Position=UDim2.fromScale(0.6,0),Size=UDim2.new(0.4,0,0,g.RowHeight)},H)
self:Connect(Q.Activated,function()
P(not O)
end)
end
function h:Destroy()
for _,C in self.Connections do
C:Disconnect()
end
self.Screen:Destroy()
end
return h
end
a["Main"]=function()
local d=c("Core/Game")
local e=c("Core/PlayerData")
local f=c("Core/Config")
local g=c("Core/Body")
local h=c("Core/Mover")
local i=c("Core/World")
local j=c("Core/Places")
local k=c("Core/Gates")
local l=c("Core/Travel")
local m=c("Core/Arena")
local n=c("Core/Underworld")
local o=c("Core/Breath")
local p=c("Core/Session")
local q=c("Features/ServerHop")
local r=c("Core/Performance")
local s=c("Core/Codes")
local t=c("Core/Support")
local u=c("Core/Tower")
local v=c("Core/Dungeons")
local w=c("Core/Sanctuary")
local x=c("Combat/Threats")
local y=c("Combat/Fighter")
local z=c("Combat/SkillUser")
local A=c("Combat/FormUser")
local B=c("Combat/Loot")
local C=c("Features/AutoQuest")
local D=c("Features/AutoCraft")
local E=c("Features/AutoEquip")
local F=c("Features/AutoMastery")
local G=c("Features/AutoMainQuest")
local H=c("Features/AutoBeacon")
local I=c("Quest/Tutorial")
local J=c("Features/AutoFarm")
local K=c("Features/AutoTower")
local L=c("Features/AutoDungeon")
local M=c("Features/AutoSanctuary")
local N=c("Features/AutoWorldBoss")
local O=c("Features/AutoKrampus")
local P=c("Features/ForgeFeature")
local Q=c("Features/AutoUpgrade")
local R=c("Features/AutoMerge")
local S=c("Features/AutoDismantle")
local T=c("Features/AutoReroll")
local U=c("Features/AutoSpin")
local V=c("UI/Window")
local W=getgenv()
if W.AscendiaOnline then
W.AscendiaOnline:Destroy()
end
local X={}
X.__index=X
local Y=8
function X.new()
local self=setmetatable({Running=true},X)
self.Config=f.new()
self.CombatSettings=self.Config:Section("Combat",{
Mode=x.Modes[1],Speed=45,RetreatPercent=35,ResumePercent=95,
AttackStyle=z.Styles[1],Skills={},StaminaReserve=20,AvoidContested=true,
UsePowers=true,Powers={},FormWhen=A.When[1],GaugePercent=50,
})
self.Game=d.new()
self.Data=e.new(self.Game)
self.Body=g.new()
self.Movement=self.Config:Section("Movement",{Mode=C.Movements[1],UseMount=true,MountFrom=150,PauseOnInput=true,Farm=true})
f.Choice(self.Movement,"Mode",C.Movements)
self.Mover=h.new(self.Game,self.CombatSettings,self.Movement)
self.Mover.NavigateWhen=function()
local aa=self.Body.Holder
if self.Tower.Walks and self.Tower:Walks(aa~=nil and aa==self.TowerRun)then
return true
end
return self.Movement.Mode=="Sprint"and aa~=nil
and(aa==self.Quest or aa==self.MainQuest or self.Movement.Farm and(aa==self.Farm or aa==self.TowerRun and self.Tower.Connect~=nil))
end
self.Mover.HopWhen=function()
return not(self.Tower.Connect and self.Tower:Inside())
end
self.Arena=(workspace:GetAttribute("Floor")==3 and n or m).new(self.Game,self.Mover)
self.Breath=o.new(self.Game,self.Body,self.Mover)
local aa,ab=workspace:GetAttribute("Floor")==2,workspace:GetAttribute("Floor")==3
self.Tower=(aa and w or ab and v or u).new(self.Game,self.Mover)
self.Gates=k.new(self.Game)
self.World=i.new(self.Game,self.CombatSettings,self.Arena,self.Tower,self.Gates)
self.Mover.Navigator.Regions.Dangers=function()
return self.World:Dangers(self.Data:Level()+Y)
end
self.Places=j.new(self.Game,self.Config,self.Gates)
self.Travel=l.new(self.Game,self.Data,self.Mover,self.World,self.Places,
self.Config:Section("Travel",{FastTravel=true,AutoHome=true}))
self.Threats=x.new(self.Game,self.Mover,self.CombatSettings)
self.SkillUser=z.new(self.Game,self.Data,self.Threats,self.CombatSettings)
self.FormUser=A.new(self.Game,self.Data,self.CombatSettings,self.SkillUser)
self.Fighter=y.new(self.Game,self.Data,self.Mover,self.CombatSettings,self.SkillUser,self.FormUser)
self.Mover.Rider.Forbidden=function()
return self.Fighter.Resting==true or ab and self.Tower:Inside()
end
self.Loot=B.new(self.Game,self.Mover,self.Travel)
self.Quest=C.new(self,self.Config:Section("Quest",{
Tiers={"F","C"},MaxQuests=3,Goal=C.Goals[1],
LevelTolerance=0,Minibosses=false,CancelBlocked=false,
}))
self.Craft=D.new(self,self.Config:Section("Craft",{
Items={},Amount=1,BuyMaterials=true,FarmBosses=false,LevelTolerance=0,
}))
self.Upgrade=Q.new(self,self.Config:Section("Upgrade",{
Weapons={},Attempts=1,TargetLevel=5,KeepMarks=0,
}))
self.Merge=R.new(self,self.Config:Section("Merge",{Weapons={},Times=1,TargetMerge=2}))
self.Dismantle=S.new(self,self.Config:Section("Dismantle",{
Weapons={},Rarities={},MaxQuality=50,MaxLevel=0,Times=1,KeepMarks=0,
}))
self.Reroll=T.new(self,self.Config:Section("Reroll",{
Weapons={},Attempts=1,TargetQuality=90,KeepCrowns=0,
}))
self.Spin=U.new(self,self.Config:Section("Spin",{
Kinds=table.clone(U.Kinds),Rarity=U.Rarities[1],Race={},Lineage={},Blessing={},Replace={},KeepSpins=0,
}))
f.Choice(self.Spin.Settings,"Rarity",U.Rarities)
self.Equip=E.new(self,self.Config:Section("Equip",{
Weapon=true,Armor=true,Accessories=true,
Classes={},AllowBows=false,AccessoryGoal=E.AccessoryGoals[1],
}))
self.Mastery=F.new(self,self.Config:Section("Mastery",{
Trees=table.clone(F.Categories),Goal=F.Goals[1],
SharedFirst=F.SharedFirst[1],KeepMarks=0,UseRare=true,
}))
f.Choice(self.Mastery.Settings,"Goal",F.Goals)
f.Choice(self.Mastery.Settings,"SharedFirst",F.SharedFirst)
f.Choice(self.CombatSettings,"Mode",x.Modes)
f.Choice(self.CombatSettings,"AttackStyle",z.Styles)
f.Choice(self.CombatSettings,"FormWhen",A.When)
f.Choice(self.Quest.Settings,"Goal",C.Goals)
f.Choice(self.Equip.Settings,"AccessoryGoal",E.AccessoryGoals)
self.Tutorial=I.new(self)
self.MainQuest=G.new(self,{})
self.Beacon=H.new(self,{})
self.Farm=J.new(self,self.Config:Section("Farm",{Mobs={},KillLimit=0}))
local ac=aa and M or ab and L or K
self.TowerRun=ac.new(self,self.Config:Section(aa and"Sanctuary"or ab and"Dungeon"or"Tower",{
Bosses=table.clone(ac.Bosses),Enemies=table.clone(ac.Enemies),KillLimit=0,AttuneGate=false,
}))
self.WorldBoss=N.new(self,
(workspace:GetAttribute("Floor")or 1)==1 and self.Config:Section("WorldBoss1",{MinLevel=45,LeaveWhenCredited=false})
or self.Config:Section("WorldBoss",{MinLevel=60,LeaveWhenCredited=false}))
self.Krampus=O.new(self,self.Config:Section("Christmas",{KillLimit=0,Buy={}}))
self.ServerHop=q.new(self,self.Config:Section("ServerHop",{MaxPing=150}))
self.Features={self.ServerHop,self.Krampus,self.WorldBoss,self.TowerRun,self.Farm,self.MainQuest,self.Beacon,self.Equip,self.Mastery,self.Quest,self.Craft,self.Upgrade,self.Merge,self.Dismantle,self.Reroll,self.Spin}
self.Session=p.new(self.Game,self.Config:Section("Session",{Resume=true,SendInput=true}),function()
return self:Capture()
end)
self.Codes=s.new(self.Game,self.Data,self.Config:Section("Codes",{Auto=false,IncludeBoosts=false,Expired={}}),function()
self.Config:Save()
end)
self.Performance=r.new(self.Config:Section("Performance",{
LimitFps=false,MaxFps=30,HideEffects=false,NoShadows=false,
SimpleMaterials=false,HideTextures=false,NoRendering=false,
}))
self:BuildWindow()
self.Performance:Apply()
self.FormUser:Start()
return self
end
function X:Capture()
local aa={}
for _,ac in{self.Krampus,self.WorldBoss,self.TowerRun,self.Farm,self.MainQuest,self.Beacon,self.Equip,self.Mastery,self.Quest}do
if ac.Enabled then
table.insert(aa,ac.Name)
end
end
return{Features=aa,Parry=self.Threats.Enabled,FarmCount=self.Farm.Count or 0,TowerCount=self.TowerRun.Count or 0}
end
function X:Resume(aa)
if aa.Parry then
self.Threats:SetEnabled(true)
self.RenderParry(true)
end
for _,ac in self.Features do
if table.find(aa.Features,ac.Name)then
ac:Start()
end
end
if self.Farm.Enabled then
self.Farm.Count=aa.FarmCount
end
if self.TowerRun.Enabled then
self.TowerRun.Count=aa.TowerCount
end
end
local function Z(aa,ab)
return function()
local ac={}
for _,ae in aa do
table.insert(ac,{Value=ae,Text=ab and ab(ae)or ae})
end
return ac
end
end
function X:FeatureSwitch(ab)
ab.OnChanged=self.Window:Switch(ab.Name,false,function(ac)
if ac then
ab:Start()
else
ab:Stop()
end
end)
self.Window:Status(function()
return"Status: "..ab.Status
end)
end
function X:BossTimers()
local ab={}
for _,ad in self.World:Bosses()do
local ae=self.Game:MobData(ad.Id)
table.insert(ab,("%s Lv %d: %s"):format(ae and ae.displayName or ad.Id,ad.Level,
ad.Ready and"alive"or ad.Seconds>0 and("respawns in %ds"):format(ad.Seconds)or"not here"))
end
return#ab>0 and table.concat(ab,"\n")or"No boss in reach"
end
function X:BuildTowerPage(ab)
self:FeatureSwitch(self.TowerRun)
ab:Status(function()
return self.TowerRun:BossStatus()
end)
local ac=self.TowerRun.Settings
local function ad(ae)
local af=self.Game:MobData(ae)
return("%s  Lv %d"):format(af.displayName or ae,af.level or 0)
end
ab:Dropdown("Bosses",ac,"Bosses",Z(self.TowerRun.Bosses,ad),true)
ab:Dropdown(self.TowerRun.EnemyLabel or"Also fight",ac,"Enemies",Z(self.TowerRun.Enemies,ad),true)
ab:Number("Stop after boss kills (0 = never)",ac,"KillLimit",0,100000)
if self.TowerRun.FinalBoss then
ab:Toggle("Attune World Gate after "..self.TowerRun.FinalBoss,ac,"AttuneGate")
end
end
function X:BuildWindow()
local ab=V.new("Ascendia Online",function()
self:Destroy()
end,function()
self.Config:Save()
self.Performance:Apply()
end)
self.Window=ab
local function ac()
return P.WeaponOptions(self)
end
ab:Page("Quest")
self:FeatureSwitch(self.MainQuest)
self:FeatureSwitch(self.Quest)
ab:Title("Movement for quests")
ab:Dropdown("Movement",self.Movement,"Mode",Z(C.Movements))
ab:Toggle("Sprint: ride a mount when far",self.Movement,"UseMount")
ab:Number("Sprint: mount from (studs)",self.Movement,"MountFrom",60,2000)
ab:Toggle("Sprint: also for Auto Farm",self.Movement,"Farm")
ab:Toggle("Sprint: pause while I move",self.Movement,"PauseOnInput")
ab:Status(function()
return self.Mover:TravelStatus()
end)
ab:Status(function()
return"Auto Quest: "..self.Quest:State()
end)
ab:Title("Quest choices")
local ad=self.Quest.Settings
ab:Dropdown("Quest rarity",ad,"Tiers",Z(C.Tiers,function(ae)
return C.TierLabel(self,ae)
end),true)
ab:Dropdown("Best value by",ad,"Goal",Z(C.Goals))
ab:Number("Quests at once",ad,"MaxQuests",1,3)
ab:Number("Levels above mine",ad,"LevelTolerance",0,50)
ab:Toggle("Include miniboss quests",ad,"Minibosses")
ab:Toggle("Cancel impossible quests",ad,"CancelBlocked")
ab:Button("Active quests","Cancel all",function()
self.Quest:CancelAll()
end,true)
ab:Title("Travel")
self:FeatureSwitch(self.Beacon)
ab:Toggle("Fast travel (free trips only)",self.Travel.Settings,"FastTravel")
ab:Toggle("Set spawn at quest beacon",self.Travel.Settings,"AutoHome")
ab:Page("Farm")
self:FeatureSwitch(self.Farm)
local ae=self.Farm.Settings
ab:Dropdown("Mobs",ae,"Mobs",function()
return J.Options(self)
end,true)
ab:Number("Stop after kills (0 = never)",ae,"KillLimit",0,100000)
ab:Title("World boss")
self:FeatureSwitch(self.WorldBoss)
ab:Number("Join from my level",self.WorldBoss.Settings,"MinLevel",1,200)
ab:Toggle("Leave once reward is secured",self.WorldBoss.Settings,"LeaveWhenCredited")
ab:Title("Boss timers")
ab:Status(function()
return self:BossTimers()
end)
ab:Page("Tower")
if workspace:GetAttribute("Floor")==O.Floor then
ab:Status(function()
return"There is no tower on the event floor."
end)
else
self:BuildTowerPage(ab)
end
ab:Page("Event")
ab:Title("Christmas: Krampus")
self:FeatureSwitch(self.Krampus)
ab:Status(function()
return self.Krampus:Summary()
end)
ab:Number("Stop after rewards (0 = never)",self.Krampus.Settings,"KillLimit",0,100000)
ab:Title("Candy Shop")
ab:Dropdown("Buy when affordable",self.Krampus.Settings,"Buy",function()
return self.Krampus:ShopOptions()
end,true,"Nothing")
ab:Page("Combat")
local af=self.CombatSettings
self.RenderParry=ab:Switch("Auto Parry / Evade",false,function(ag)
self.Threats:SetEnabled(ag)
end)
ab:Status(function()
return("Parries: %d  |  Evades: %d  |  Skills: %d  |  Kills: %d"):format(
self.Threats.Parries,self.Threats.Evades,self.SkillUser.Casts,self.Fighter.Kills)
end)
ab:Dropdown("Attack style",af,"AttackStyle",Z(z.Styles))
ab:Dropdown("Skills to use",af,"Skills",function()
return self.SkillUser:Options()
end,true,"All")
ab:Title("Race & lineage")
ab:Toggle("Use race & lineage skills",af,"UsePowers")
ab:Dropdown("Race & lineage skills to use",af,"Powers",function()
local ag=self.SkillUser:Options(true)
for _,ai in self.FormUser:Options()do
table.insert(ag,ai)
end
table.sort(ag,function(ah,ai)
return ah.Text<ai.Text
end)
return ag
end,true,"All")
ab:Dropdown("Turn on gauge forms",af,"FormWhen",Z(A.When))
ab:Number("Turn on at gauge % or more",af,"GaugePercent",5,100)
ab:Status(function()
return self.FormUser:Summary()
end)
ab:Title("Defense")
ab:Number("Keep stamina for parry %",af,"StaminaReserve",0,90)
ab:Dropdown("Defense mode",af,"Mode",Z(x.Modes))
ab:Number("Move speed",af,"Speed",16,120)
ab:Number("Retreat below HP %",af,"RetreatPercent",0,80)
ab:Number("Resume at HP %",af,"ResumePercent",40,100)
ab:Toggle("Avoid other players' mobs",af,"AvoidContested")
ab:Page("Equip")
self:FeatureSwitch(self.Equip)
local ag=self.Equip.Settings
ab:Toggle("Weapon",ag,"Weapon")
ab:Toggle("Armor",ag,"Armor")
ab:Toggle("Accessories",ag,"Accessories")
ab:Dropdown("Weapon types",ag,"Classes",function()
return E.ClassOptions(self)
end,true,"All")
ab:Toggle("Allow bows (needs arrows)",ag,"AllowBows")
ab:Dropdown("Accessory priority",ag,"AccessoryGoal",Z(E.AccessoryGoals))
ab:Page("Mastery")
self:FeatureSwitch(self.Mastery)
local ah=self.Mastery.Settings
ab:Status(function()
return self.Mastery:Summary()
end)
ab:Dropdown("Skill trees",ah,"Trees",Z(F.Categories),true)
ab:Dropdown("Choose by",ah,"Goal",Z(F.Goals))
ab:Dropdown("Shared points go first to",ah,"SharedFirst",Z(F.SharedFirst))
ab:Number("Keep at least (Marks)",ah,"KeepMarks",0,10000000)
ab:Toggle("Use Moonstones and rare materials",ah,"UseRare")
ab:Page("Craft")
self:FeatureSwitch(self.Craft)
local ai=self.Craft.Settings
ab:Dropdown("Items",ai,"Items",function()
return D.Options(self)
end,true)
ab:Number("Amount per item",ai,"Amount",1,100)
ab:Toggle("Buy materials at merchant",ai,"BuyMaterials")
ab:Toggle("Allow boss farming",ai,"FarmBosses")
ab:Number("Mob levels above mine",ai,"LevelTolerance",0,50)
ab:Page("Upgrade")
self:FeatureSwitch(self.Upgrade)
local aj=self.Upgrade.Settings
ab:Dropdown("Weapons",aj,"Weapons",ac,true)
ab:Number("Attempts per weapon",aj,"Attempts",1,500)
ab:Number("Stop at level +",aj,"TargetLevel",1,self.Game.Upgrades.MaxLevel)
ab:Number("Keep at least (Marks)",aj,"KeepMarks",0,10000000)
ab:Page("Merge")
self:FeatureSwitch(self.Merge)
local ak=self.Merge.Settings
ab:Dropdown("Base weapons",ak,"Weapons",ac,true)
ab:Number("Number of merges",ak,"Times",1,100)
ab:Number("Stop at merge tier",ak,"TargetMerge",1,self.Game.Upgrades.MaxMerge)
ab:Page("Dismantle")
self:FeatureSwitch(self.Dismantle)
local al=self.Dismantle.Settings
ab:Status(function()
return"Permanent! Will destroy: "..self.Dismantle:Preview()
end)
ab:Dropdown("Specific weapons",al,"Weapons",ac,true)
ab:Dropdown("Or by rarity",al,"Rarities",Z(self.Game.Rarities.Order),true)
ab:Number("By rarity: max quality %",al,"MaxQuality",0,100)
ab:Number("By rarity: max level +",al,"MaxLevel",0,20)
ab:Number("How many",al,"Times",1,500)
ab:Number("Keep at least (Marks)",al,"KeepMarks",0,10000000)
ab:Page("Reroll")
self:FeatureSwitch(self.Reroll)
local am=self.Reroll.Settings
ab:Dropdown("Weapons",am,"Weapons",ac,true)
ab:Number("Attempts per weapon",am,"Attempts",1,500)
ab:Number("Target quality %",am,"TargetQuality",1,100)
ab:Number("Keep at least (Crowns)",am,"KeepCrowns",0,1000000)
ab:Page("Spin")
self:FeatureSwitch(self.Spin)
ab:Status(function()
return self.Spin:Summary()
end)
local an=self.Spin.Settings
ab:Dropdown("Spin",an,"Kinds",Z(U.Kinds),true)
ab:Dropdown("Stop at",an,"Rarity",Z(U.Rarities,function(ao)
return ao.." or better"
end))
ab:Title("Only stop at these (overrides rarity)")
for _,ap in U.Kinds do
ab:Dropdown(ap,an,ap,function()
return self.Spin:Options(ap)
end,true,"By rarity")
end
ab:Title("Safety")
ab:Dropdown("May replace a Legendary or better",an,"Replace",Z(U.Kinds),true,"Never")
ab:Number("Keep at least (spins of each)",an,"KeepSpins",0,100)
ab:Page("Codes")
local ao=self.Codes
ab:Toggle("Redeem new codes automatically",ao.Settings,"Auto")
ab:Toggle("Include timed boosts (start at once)",ao.Settings,"IncludeBoosts")
ab:Button("Unused codes","Redeem all",function()
task.spawn(ao.RedeemAll,ao)
end)
ab:Status(function()
return ao:Status()
end)
ab:Page("Performance")
local ap=self.Performance
ab:Status(function()
return ap:Status()
end)
ab:Toggle("Limit FPS",ap.Settings,"LimitFps")
ab:Number("Max FPS",ap.Settings,"MaxFps",15,120)
ab:Toggle("Hide effects and particles",ap.Settings,"HideEffects")
ab:Toggle("No shadows and lights",ap.Settings,"NoShadows")
ab:Toggle("Plain materials",ap.Settings,"SimpleMaterials")
ab:Toggle("Hide textures and decals",ap.Settings,"HideTextures")
ab:Toggle("Turn off 3D view (for AFK)",ap.Settings,"NoRendering")
ab:Page("Session")
ab:Status(t.Status)
local aq=self.Session
ab:Toggle("Anti AFK (send input when idle)",aq.Settings,"SendInput")
ab:Status(function()
return aq:InputStatus()
end)
local ar=ab:Switch("Anti AFK backup (rejoin before idle kick)",aq:AntiAfk(),function(ar)
aq:SetAntiAfk(ar)
end)
ab:Connect(self.Game.Player:GetAttributeChangedSignal("AutoRejoin"),function()
ar(aq:AntiAfk())
end)
ab:Toggle("Resume features after rejoin",aq.Settings,"Resume")
ab:Status(function()
return"Status: "..aq:Status()
end)
ab:Title("Quietest server on this floor")
ab:Status(function()
return self.ServerHop:Summary()
end)
self:FeatureSwitch(self.ServerHop)
ab:Number("Highest ping in ms (0 = any)",self.ServerHop.Settings,"MaxPing",0,1000)
task.spawn(function()
while self.Running do
ab:Refresh()
task.wait(0.3)
end
end)
end
function X:Destroy()
if not self.Running then
return
end
self.Running=false
for _,ac in self.Features do
ac:Stop()
end
self.WorldBoss:Destroy()
self.Krampus:Destroy()
self.Threats:Destroy()
self.FormUser:Destroy()
self.Breath:Destroy()
self.Session:Destroy()
self.Performance:Destroy()
self.Codes:Destroy()
self.Tower:Destroy()
self.Loot:Destroy()
self.Mover:Destroy()
self.Window:Destroy()
W.AscendiaOnline=nil
end
local aa,ab=pcall(X.new)
if not aa then
t.Notify("Could not start: "..tostring(ab))
return
end
W.AscendiaOnline=ab
if W.AscendiaResume then
W.AscendiaOnline:Resume(W.AscendiaResume)
W.AscendiaResume=nil
end
print("[Ascendia] ready")
end
local d,e=pcall(c,"Main")
if not d then
warn("[Ascendia]",e)
pcall(function()
game:GetService("StarterGui"):SetCore("SendNotification",{Title="Ascendia Online",Text="Could not load: "..tostring(e),Duration=30})
end)
end
