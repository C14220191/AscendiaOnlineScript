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
self.Onboarding=self:Load(j.Onboarding)
self.Water=self:Load(i.Services.WaterLevel)
self.Merchant=self:Load(j.Merchant)
self.ZoneGates=self:Load(j.ZoneGates)
self.Weapon=self:Load(k.WeaponController)
self.Skills=self:Load(k.Skills)
self.Forge=self:Load(k.Forge)
self.Stand=self:Load(k.Stand)
self.Menu=self:Load(k.Menu)
self.Settings=self:Load(k.Settings)
self.Cinematic=self:Load(k.Cinematic)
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
return setmetatable({Holder=nil,Waiting={}},d)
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
function d:Acquire(f,g)
if self.Holder==f then
return true
end
self.Waiting[f]=true
while g()do
if not self.Holder and self:HighestWaiting()==f then
self.Waiting[f]=nil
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
a["Core/Mover"]=function()
local d=game:GetService("RunService")
local e={}
e.__index=e
local f=3
local g={"Alive","Townsfolk","OasisGivers","Temp","ClientEffects","ClientVFX","CruelSunFX","QuestChests"}
local h=0.3
function e.new(i,j)
local self=setmetatable({},e)
self.Game=i
self.Settings=j
self.Goal=nil
self.Evade=nil
self.Touched={}
self.Ray=RaycastParams.new()
self.Ray.FilterType=Enum.RaycastFilterType.Include
self.Ray.IgnoreWater=true
self.Ray.RespectCanCollide=true
self.Connections={
d.Heartbeat:Connect(function(l)
self:Update(l)
end),
d.Stepped:Connect(function()
self:UpdateCollision()
end),
}
return self
end
function e:IsMoving()
return self.Goal~=nil or self.Evade~=nil or self.Breathing~=nil
end
function e:UpdateGround()
local j=workspace:FindFirstChild("Map")
local k=j and{"Map","Dungeons","Sanctuaries"}or g
local l=j and{workspace.Terrain}or{}
for _,n in k do
table.insert(l,workspace:FindFirstChild(n))
end
self.Ray.FilterType=j and Enum.RaycastFilterType.Include or Enum.RaycastFilterType.Exclude
self.Ray.FilterDescendantsInstances=l
end
function e:GroundY(j,k)
k=k or 12
self:UpdateGround()
local l=workspace:Raycast(j+Vector3.new(0,k,0),Vector3.new(0,-48-k,0),self.Ray)
return l and l.Position.Y+f or nil
end
function e:Update(j)
if self.Evade and os.clock()>self.Evade.Until then
self.Evade=nil
end
if not self:IsMoving()then
return
end
local _,_,m=self.Game:Character()
if not m then
return
end
local n
if self.Breathing then
n=m.CFrame.Rotation+self.Breathing.Position
elseif self.Evade then
n=m.CFrame.Rotation+self.Evade.Position
else
n=self.Goal()
end
if n then
self:StepTowards(m,n,j)
end
end
function e:StepTowards(j,k,l)
local m=k.Position-j.Position
local n=self.Settings.Speed*math.min(l,0.1)
if m.Magnitude<=n then
j.CFrame=k
else
local o=j.Position+m.Unit*n
if(m*Vector3.new(1,0,1)).Magnitude>12 then
local p=self:GroundY(o)
if p then
o=Vector3.new(o.X,math.max(o.Y,p),o.Z)
end
end
local p=m*Vector3.new(1,0,1)
if p.Magnitude>12 then
j.CFrame=CFrame.lookAlong(o,p)
else
j.CFrame=k.Rotation+o
end
end
j.AssemblyLinearVelocity=Vector3.zero
end
function e:UpdateCollision()
local j=self:IsMoving()and self.Game:Character()
if j then
for _,l in j:GetChildren()do
if l:IsA("BasePart")and l.CanCollide then
l.CanCollide=false
self.Touched[l]=true
end
end
elseif next(self.Touched)then
for k in self.Touched do
k.CanCollide=true
end
table.clear(self.Touched)
end
end
function e:Follow(j)
self.Goal=j
end
function e:Stop()
self.Goal=nil
end
function e:EvadeTo(j,k)
self.Evade={Position=j,Until=os.clock()+k}
end
function e:DistanceTo(j)
local _,_,m=self.Game:Character()
return m and(m.Position-j).Magnitude or math.huge
end
function e:MoveTo(j,k,l)
local m=self:GroundY(j,l)
local n=m and Vector3.new(j.X,m,j.Z)or j
local o=os.clock()+self:DistanceTo(n)/self.Settings.Speed*2+5
self:Follow(function()
local _,_,r=self.Game:Character()
return r and r.CFrame.Rotation+n
end)
local p=false
while k()and self.Game:Character()and os.clock()<o do
if self:DistanceTo(n)<=h then
p=true
break
end
local q=task.wait()
if self.Breathing then
o+=q
end
end
self:Stop()
return p
end
function e:Destroy()
for _,k in self.Connections do
k:Disconnect()
end
self.Goal,self.Evade=nil,nil
self:UpdateCollision()
end
return e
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
function f.new(i,j,k,l,m)
return setmetatable({
Game=i,Settings=j,Arena=k,Tower=l,Gates=m,Blacklist={},
Places=f.Known[workspace:GetAttribute("Floor")or 1]or{},
},f)
end
function f:RangeOrigin()
if self.Tower:Inside()then
return self.Tower.Gate
end
return self.Arena:Inside()and self.Arena.Gates.Enter.Approach or self:Origin()
end
function f:Distance(j)
local k,l=self:Origin(),self.Arena
local m=l:Inside()
if m==l:Contains(j)then
return(j-k).Magnitude
end
local n=m and l.Gates.Leave or l.Gates.Enter
local o=m and l.Gates.Enter or l.Gates.Leave
return(n.Approach-k).Magnitude+(j-o.Approach).Magnitude
end
function f:FindBoss(j)
for _,l in e.BossSpawns:GetChildren()do
if l:GetAttribute("MobType")==j then
return l
end
end
return nil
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
if p<m and not self.Gates:Blocks(o.HumanoidRootPart.Position)and not(self.Settings.AvoidContested and self:IsContested(o)and not self:FindBoss(o:GetAttribute("MobType")))then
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
local l=nil
for _,n in self:Areas(j)do
local o=(n-k).Magnitude
l=math.min(l or o,o)
end
return l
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
local f={
[3]={
{Reason="Inside the Last Sun Dungeon",Min=Vector3.new(-3620,225,-2740),Max=Vector3.new(-3070,420,-1980)},
{Reason="Inside the Hades Dungeon",Min=Vector3.new(-10520,20,-6100),Max=Vector3.new(-10060,420,-4950)},
},
}
function d.new(g)
return setmetatable({Game=g,Lines=e[workspace:GetAttribute("Floor")or 1]or{},Rooms=f[workspace:GetAttribute("Floor")or 1]or{}},d)
end
function d:IsOpen(h)
local i=self.Game.Player:GetAttribute("GatesOpen")
return typeof(i)=="string"and i:find(","..h..",",1,true)~=nil
end
function d:Blocks(h)
for _,j in self.Lines do
if h.Z<j.Z and not self:IsOpen(j.Id)then
local k=self.Game.ZoneGates.Gates[j.Id]
return k and self.Game:Call(self.Game.ZoneGates.BlockedText,k)or"Gate is closed"
end
end
for _,j in self.Rooms do
if h:Max(j.Min)==h and h:Min(j.Max)==h then
return j.Reason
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
local m=self.Mover.Settings.Speed
local n={Seconds=self.Mover:DistanceTo(l)/m}
if not self.Settings.FastTravel
or os.clock()<self.RetryAt
or self:Attribute("InDungeon")~=nil
or self:Attribute("InSanctuary")~=nil
or self:Attribute("InVespera")~=nil then
return n
end
local o,p=self.Places:Beacons(),self:Here()
local q=n.Seconds-f
local function r(s,t,u)
if u~=p and u~=s and self:Attuned(u)and self:IsFree(s or p,u)then
local v=math.max(t,self:Wait())+e+(o[u]-l).Magnitude/m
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
r(t,self.Mover:DistanceTo(u)/m,s)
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
if p:Inside()and not p:Contains(l)and not p:Leave(n)then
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
local e={}
e.__index=e
e.ScriptPath="AscendiaOnline/AscendiaOnline.luau"
e.ScriptUrl="https://raw.githubusercontent.com/C14220191/AscendiaOnlineScript/main/AscendiaOnline.luau"
local f=[[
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
local path, url = %q, %q
local source = isfile and readfile and isfile(path) and readfile(path)
for _ = 1, 3 do -- unduhan bisa gagal sesaat setelah pindah server
	if source then break end
	local ok, body = pcall(game.HttpGet, game, url)
	source = ok and body
	if not source then task.wait(3) end
end
if not source then
	getgenv().AscendiaResume = nil
	return warn("[Ascendia] could not download the script to resume")
end
loadstring(source, "AscendiaOnline")()
]]
function e.new(g,h,i)
local self=setmetatable({
Game=g,Settings=h,Capture=i,Queued=false,
},e)
self.Connection=g.Player.OnTeleport:Connect(function(k)
self:OnTeleport(k)
end)
return self
end
function e:CanResume()
return queue_on_teleport~=nil
end
function e:AntiAfk()
return self.Game.Player:GetAttribute("AutoRejoin")==true
end
function e:SetAntiAfk(h)
self.Game:Call(self.Game.Settings.Set,"AutoRejoin",h)
end
function e:Status()
if self.Failed then
return"Last teleport failed"
elseif not self:AntiAfk()then
return"Anti AFK is off: Roblox kicks after 20 idle minutes"
elseif self.Settings.Resume and not self:CanResume()then
return"Rejoins at 17 idle minutes, but cannot resume: this executor has no queue_on_teleport"
end
return"Rejoins at 17 idle minutes"..(self.Settings.Resume and", then resumes features"or"")
end
function e:OnTeleport(h)
self.Failed=h==Enum.TeleportState.Failed
if not self.Failed and not self.Queued and self.Settings.Resume and self:CanResume()then
self.Queued=true
local i=d:JSONEncode(self.Capture())
queue_on_teleport(f:format(game.GameId,i,e.ScriptPath,e.ScriptUrl))
end
end
function e:Destroy()
self.Connection:Disconnect()
end
return e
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
local g=2.5
local h=10
local i=3
local j=120
local k=1800
function f.new(l,m,n,o)
local self=setmetatable({
Game=l,Data=m,Settings=n,OnExpired=o,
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
local m={}
local n=e.Modules.Data:FindFirstChild("UpdateLog")
local o,p=pcall(function()
return n and self.Game:Load(n)
end)
for _,r in o and p and p.Entries or{}do
for _,t in r.Sections or{}do
for _,v in(t.Title=="Codes"or t.Title=="Code")and t.Lines or{}do
local w,x=v:match("^(%w+) %- (.+)$")
if w then
local y=x:lower()
table.insert(m,{Code=w,Reward=x,Boost=y:find("hour")~=nil or y:find("minute")~=nil})
end
end
end
end
return m
end
function f:FromOnline()
local m,n=pcall(function()
return d:JSONDecode(game:HttpGet(f.ListUrl))
end)
self.Offline=not m or typeof(n)~="table"
return self.Offline and{}or n
end
function f:Refresh()
local m,n={},{}
for _,p in{self:FromOnline(),self:FromGame()}do
for _,r in p do
local s=typeof(r)=="table"and typeof(r.Code)=="string"and r.Code:upper()
if s and not n[s]then
n[s]=true
table.insert(m,{Code=s,Reward=tostring(r.Reward or"unknown reward"),Boost=r.Boost==true,Expired=r.Expired==true})
end
end
end
self.List=m
end
function f:IsRedeemed(m)
return self.Data:Node("RedeemedCodes",m)~=nil
end
function f:IsExpired(m)
return m.Expired or table.find(self.Settings.Expired,m.Code)~=nil
end
function f:Pending()
local m,n={},0
for _,p in self.List do
if not self:IsExpired(p)and not self:IsRedeemed(p.Code)and not self.Results[p.Code]then
if p.Boost and not self.Settings.IncludeBoosts then
n+=1
else
table.insert(m,p)
end
end
end
return m,n
end
function f:Send(m)
local n=nil
self.Game:Call(self.Game.Settings.Redeem,m,function(o,p)
n={Ok=o==true,Message=tostring(p or(o and"Redeemed"or"Not valid"))}
end)
local o=os.clock()+h
while self.Running and not n and os.clock()<o do
task.wait(0.1)
end
if not n or n.Message:find("reach the server")then
return nil,"No answer from the server"
end
return n.Ok,n.Message
end
local function l(m,n)
if m~=false then
return nil
elseif n:find("Slow down")then
return g*2
elseif n:find("Too many tries")then
return math.min((tonumber(n:match("(%d+)s"))or 60)+1,j)
end
return nil
end
function f:Redeem(n)
local o,p=self:Send(n.Code)
for _=2,i do
local r=l(o,p)
if not r or not self.Running then
break
end
if r>g*2 then
self.Message=("Too many tries, continuing in %ds"):format(r)
end
local s=os.clock()+r
while self.Running and os.clock()<s do
task.wait(0.5)
end
if self.Running then
o,p=self:Send(n.Code)
end
end
if o==nil or l(o,p)then
return false
end
if not o and p:find("expired")then
table.insert(self.Settings.Expired,n.Code)
self.OnExpired()
end
self.Results[n.Code]={Ok=o,Text=o and n.Reward or p}
return o
end
function f:RedeemAll()
if self.Busy then
return
end
self.Busy=true
self.NextCheck=os.clock()+k
local n,o=pcall(function()
self.Message="Loading the code list..."
self:Refresh()
local n,o=self:Pending(),0
for p,q in n do
if not self.Running then
return
end
self.Message=("Trying %s (%d/%d)"):format(q.Code,p,#n)
if self:Redeem(q)then
o+=1
end
task.wait(g)
end
self.Message=#self.List==0 and"Could not load the code list"
or#n==0 and"No new codes"or("Done: %d new rewards"):format(o)
end)
if not n then
self.Message="Error: "..tostring(o)
warn("[Ascendia] codes:",o)
end
self.Busy=false
end
function f:Status()
local n,o,p={"Status: "..self.Message},0,0
for _,r in self.List do
if self:IsRedeemed(r.Code)then
o+=1
elseif self:IsExpired(r)then
p+=1
end
end
local _,r=self:Pending()
if#self.List>0 then
table.insert(n,("%d known codes: %d used on this account, %d expired"):format(#self.List,o,p))
end
if self.Offline then
table.insert(n,"Online code list unavailable, using only the codes listed in the game")
end
if r>0 then
table.insert(n,("%d timed boosts skipped"):format(r))
end
for _,t in self.List do
local u=self.Results[t.Code]
if u then
table.insert(n,("%s: %s"):format(t.Code,u.Text))
end
end
return table.concat(n,"\n")
end
function f:Destroy()
self.Running=false
end
return f
end
a["Core/Support"]=function()
local d=game:GetService("StarterGui")
local e={}
local f={
{"setthreadidentity","the script may not start"},
{"fireproximityprompt","dungeon doors, the Hades gate and some visit quests will not work"},
{"readfile","choices are not remembered"},
{"writefile","choices are not saved"},
{"isfolder","choices are not saved"},
{"makefolder","choices are not saved"},
{"setfpscap","the FPS limit will not work"},
{"queue_on_teleport","no resume after rejoin"},
}
function e.Status()
local g,h=getgenv(),{}
for _,j in f do
if g[j[1]]==nil then
table.insert(h,("Missing %s: %s"):format(j[1],j[2]))
end
end
return#h==0 and"Executor: all needed functions found"or table.concat(h,"\n")
end
function e.Notify(g)
warn("[Ascendia]",g)
pcall(d.SetCore,d,"SendNotification",{Title="Ascendia Online",Text=g,Duration=15})
end
return e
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
function d.new(l,m)
local self=setmetatable({Game=l,Mover=m,Notice=nil},d)
local o=game:GetService("ReplicatedStorage"):FindFirstChild("DungeonNotice")
if o then
self.Connection=o.OnClientEvent:Connect(function(p)
self.Notice=tostring(p)
end)
end
return self
end
function d:Contains(m)
return(workspace:GetAttribute("Floor")or 1)==1
and m.X>=f.X and m.X<=g.X
and m.Z>=f.Y and m.Z<=g.Y
end
function d:Inside()
return self.Game.Player:GetAttribute("InDungeon")==e
end
function d:InLower()
local _,_,o=self.Game:Character()
return o~=nil and self:Contains(o.Position)and o.Position.Y<h
end
function d:Map()
local _,_,o=self.Game:Character()
local p=workspace:FindFirstChild("Dungeons")
local q,r=nil,math.huge
for _,t in p and o and p:GetChildren()or{}do
if t.Name:find(e,1,true)then
local u=(t:GetPivot().Position-o.Position).Magnitude
if u<r then
q,r=t,u
end
end
end
return q
end
local function l(m,n)
local o={}
for _,q in n and n:GetChildren()or{}do
local r=tonumber(q.Name:match("^(%d+)_"))
if r and q:IsA("Model")and i[q:GetAttribute("Role")]then
table.insert(o,{Number=r,Position=q:GetPivot().Position})
end
end
table.sort(o,function(p,q)
return p.Number<q.Number
end)
for _,q in o do
table.insert(m,q.Position)
end
end
function d:Route()
local n,o=self:Map(),{}
if not n then
return o
end
if not self:InLower()then
l(o,n:FindFirstChild("Maze"))
return o
end
local p=n:FindFirstChild("MossGallery")
l(o,p)
local q=p and p:FindFirstChild("Descent")
for r=1,j do
local s=q and q:FindFirstChild("Landing"..r,true)
local t=s and s:FindFirstChild("Collide_1",true)
if t then
table.insert(o,t.Position+Vector3.new(0,1,0))
end
end
local r=p and p:FindFirstChild("BossHollow")
if r then
local s=r:GetPivot().Position
table.insert(o,s+Vector3.new(0,1,78))
table.insert(o,s+Vector3.new(0,1,0))
end
return o
end
local function m(n,o)
local p,q=nil,math.huge
for r,s in n do
local t=(s-o).Magnitude
if t<q then
p,q=r,t
end
end
return p
end
function d:Walk(o,p)
local q=self:Route()
local _,_,t=self.Game:Character()
if#q==0 or not t then
task.wait(1)
return false
end
local u,v=m(q,o),m(q,t.Position)
local w=u>=v and 1 or-1
if v~=u and(q[v+w]-q[v]):Dot(t.Position-q[v])>0 then
v+=w
end
while p()do
if not self.Mover:MoveTo(q[v],p)then
return false
elseif v==u then
return true
end
v+=w
end
return false
end
function d:UseDoor(o,p,q)
local _,_,t=self.Game:Character()
local u,v=nil,k
for _,x in{workspace:FindFirstChild("Dungeons"),workspace:FindFirstChild("TowerGrounds")}do
for _,z in x:GetDescendants()do
if t and z:IsA("ProximityPrompt")and z.Name==o and z.Enabled then
local A=z.Parent
local B=A:IsA("Attachment")and A.WorldPosition or A:IsA("BasePart")and A.Position
local C=B and(B-t.Position).Magnitude
if C and C<v then
u,v=z,C
end
end
end
end
if not u or not q()then
return false
end
self.Notice=nil
fireproximityprompt(u)
local w=os.clock()+12
while q()and not p()and not self.Notice and os.clock()<w do
task.wait(0.1)
end
if not p()then
return false
end
task.wait(3)
return true
end
function d:Enter(o)
return self:UseDoor("EnterRootHalls",function()
return self:Inside()
end,o)
end
function d:GoDown(o)
local p=self:Route()
if#p==0 or not self:Walk(p[#p],o)then
return false
end
return self:UseDoor("LeaveRootHalls",function()
return self:InLower()
end,o)
end
function d:GoUp(o)
local p=self:Route()
if#p==0 or not self:Walk(p[1],o)then
return false
end
return self:UseDoor("LeaveRootHalls",function()
return not self:InLower()
end,o)
end
function d:Leave(o)
if self:InLower()and not self:GoUp(o)then
return false
end
local p,q=self:Map(),self:Route()
local r=p and p:FindFirstChild("GateDoor")
if not r or#q==0 or not self:Walk(q[1],o)then
return false
end
return self.Mover:MoveTo(r:GetPivot().Position+Vector3.new(0,0,-14),o)
and self:UseDoor("LeaveRootHalls",function()
return not self:Inside()
end,o)
end
function d:Destroy()
if self.Connection then
self.Connection:Disconnect()
end
end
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
local j={Boar=CFrame.Angles(0,-math.pi/2,0)}
function e.new(k,l,m)
local self=setmetatable({},e)
self.Game=k
self.Mover=l
self.Settings=m
self.Enabled=false
self.Lesson=false
self.Active={}
self.Parries,self.Evades=0,0
self.NextParry=0
self.Unhook=k:OnEffect(function(o)
self:OnEffect(o)
end)
self.Connection=d.Heartbeat:Connect(function()
self:Update()
end)
return self
end
function e.Facing(k)
local l=k:FindFirstChild("HumanoidRootPart")
return l and l.CFrame*(j[k:GetAttribute("MobType")]or CFrame.identity)
end
local function k(l,m)
return{
Contains=function(n)
return((n-l())*i).Magnitude<=m+f
end,
Exit=function(n)
local o=(n-l())*i
local p=o.Magnitude>0.1 and o.Unit or Vector3.xAxis
return l()+p*(m+f+2)
end,
}
end
local function l(m,n,o)
return{
Contains=function(p)
local q=m():PointToObjectSpace(p)
return math.abs(q.X)<=n/2+f and math.abs(q.Z)<=o/2+f
end,
Exit=function(p)
local q=m()
local r=q:PointToObjectSpace(p)
local s=(r.X>=0 and 1 or-1)*(n/2+f+2)
return q:PointToWorldSpace(Vector3.new(s,0,r.Z))
end,
}
end
local function m(n,o)
local p={}
for _,r in n do
table.insert(p,k(function()
return r
end,o))
end
local function q(r)
for _,t in p do
if t.Contains(r)then
return t
end
end
return nil
end
return{
Contains=function(r)
return q(r)~=nil
end,
Exit=function(r)
for _=1,4 do
local t=q(r)
if not t then
break
end
r=t.Exit(r)
end
return r
end,
}
end
local function n(o,p)
if o.Request=="AttackRing"then
local q=typeof(o.Offset)=="CFrame"and o.Offset or CFrame.identity
local function r()
if typeof(o.Frame)=="CFrame"then
return o.Frame
end
local s=p.CFrame*q
return typeof(o.Position)=="Vector3"and s.Rotation+o.Position or s
end
local s,t=tonumber(o.BoxWidth),tonumber(o.BoxLength)
if s and t and s>0 and t>0 then
return l(r,s,t)
elseif tonumber(o.Radius)then
return k(function()
return r().Position
end,tonumber(o.Radius))
end
elseif o.Request=="BoarRush"and o.Action=="Windup"then
return l(function()
local q=p.Position
return CFrame.lookAlong(q,p.CFrame.RightVector*i)*CFrame.new(0,0,-o.Length/2)
end,o.Width,o.Length)
elseif o.Request=="DirewolfLeap"and o.Action=="Windup"
or o.Request=="CairnWarden"and o.Action=="CairnTell"then
return k(function()
return o.Position
end,o.Radius)
elseif o.Request=="CairnWarden"and o.Action=="RushTell"then
return l(function()
return o.Frame
end,o.Width,o.Length)
elseif o.Request=="Skaldris"and o.Action=="Icefall"then
return m(o.Spots,o.Radius)
elseif o.Request=="Skaldris"and o.Action=="DiveLine"then
return l(function()
return CFrame.lookAt(o.From,o.To)*CFrame.new(0,0,-(o.To-o.From).Magnitude/2)
end,o.Width or 26,(o.To-o.From).Magnitude)
end
return nil
end
local function o(p)
if p.Request~="AttackRing"or typeof(p.Frame)=="CFrame"or typeof(p.Position)=="Vector3"then
return nil
end
local q=typeof(p.Offset)=="CFrame"and p.Offset.Position or Vector3.zero
local r=tonumber(p.BoxLength)
local s=r and r>0 and r/2 or tonumber(p.Radius)
return s and(q*i).Magnitude+s+f
end
local p={BoarRush=1,RushTell=0.7,DiveLine=1.2}
function e:OnEffect(r)
if not(self.Enabled or self.Lesson)or typeof(r)~="table"or r.Pvp then
return
end
local s=r.Model
if typeof(s)~="Instance"or not s:IsDescendantOf(workspace.Alive.Mobs)then
return
end
local t=s:FindFirstChild("HumanoidRootPart")
local u=tonumber(r.Duration)or tonumber(r.HitIn)
local v=t and u and n(r,t)
if v then
table.insert(self.Active,{
Mob=s,
Shape=v,
HitAt=(tonumber(r.SentAt)or self.Game:Now())+u,
Unparryable=r.Unparryable==true or r.Request~="AttackRing",
Reach=o(r),
Linger=p[r.Request]or p[r.Action]or 0.2,
})
end
end
function e:Update()
if#self.Active==0 then
return
end
local r,s,t=self.Game:Character()
local u=self.Game:Now()
for v=#self.Active,1,-1 do
local w=self.Active[v]
local x=w.Mob.Parent and w.Mob:FindFirstChildOfClass("Humanoid")
local y=w.Mob:FindFirstChild("HumanoidRootPart")
if not x or x.Health<=0 or not y or u>w.HitAt+w.Linger then
table.remove(self.Active,v)
elseif r and s and(self.Enabled or self.Lesson)then
local z=w.Shape.Contains(t.Position)
if z or e.InReach(w,t.Position)then
self:React(w,t,u,z)
end
end
end
end
function e.InReach(q,r)
local s=q.Mob:FindFirstChild("HumanoidRootPart")
return q.Reach~=nil and not q.Unparryable and s~=nil
and((s.Position-r)*i).Magnitude<=q.Reach
end
function e:CanParry(r)
if r.Unparryable or self.Settings.Mode=="Evade only"and not self.Lesson then
return false
end
if r.Parried then
return true
end
local s=self.Game.Skills
return os.clock()>=self.NextParry
and s.GetCooldown("Parry")<=math.max(r.HitAt-self.Game:Now()-g,0)
and self.Game:Call(s.CanAfford,"Parry")
end
function e:React(r,s,t,u)
local v=r.HitAt-t
if self:CanParry(r)then
local w=self.Game.Player:GetNetworkPing()
if not r.Parried and v<=g+w then
r.Parried=true
self.NextParry=os.clock()+0.3
self.Parries+=1
task.spawn(function()
self.Game:Call(self.Game.Skills.Cast,"Parry")
end)
end
return
end
if u and self.Settings.Mode~="Parry only"and v<=h then
if not r.Evaded then
r.Evaded=true
self.Evades+=1
end
self.Mover:EvadeTo(self:SafePoint(r,s.Position),math.max(v,0)+r.Linger)
end
end
function e:SafePoint(r,s)
local t=e.Facing(r.Mob)
local u=(t*CFrame.new(0,0,6)).Position
local v=r.Shape.Contains(u)and r.Shape.Exit(s)or u
local w=self.Mover:GroundY(Vector3.new(v.X,s.Y,v.Z),5)
return Vector3.new(v.X,w or s.Y,v.Z)
end
function e:Imminent(r)
local _,_,u=self.Game:Character()
local v=self.Game:Now()
for _,x in u and self.Active or{}do
if x.HitAt-v<r and x.Mob.Parent
and x.Mob:FindFirstChild("HumanoidRootPart")
and(x.Shape.Contains(u.Position)or e.InReach(x,u.Position))then
return true
end
end
return false
end
function e:SetEnabled(r)
self.Enabled=r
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
local j=5
function f.new(k,l,m,n,o)
return setmetatable({Game=k,Data=l,Mover=m,Settings=n,Skills=o,Kills=0,NextEquip=0},f)
end
function f:Reach()
local l=self.Data:EquippedWeaponData()
if l and typeof(l.Projectile)=="table"then
return math.min((l.Projectile.Range or 120)*0.3,35),true
end
local m=l and l.Hitboxes and l.Hitboxes[1]
if m and typeof(m.Size)=="Vector3"and m.Offset then
local n=typeof(m.Offset)=="CFrame"and m.Offset.Position or m.Offset
return m.Size.Z/2-n.Z,false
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
function f:AttackCFrame(l,m)
local n=d.Facing(l)
local o=l:FindFirstChild("HumanoidRootPart")
if not n or not o then
return nil
end
local p=math.min(o.Size.X,o.Size.Z)/2
local q=n.LookVector*h
q=q.Magnitude>0.05 and q.Unit or Vector3.zAxis
local r=o.Position-q*(p+m*0.6)
local s=not l:GetAttribute("Swimmer")and self.Mover:GroundY(r,j)
r=Vector3.new(r.X,s or o.Position.Y,r.Z)
return CFrame.lookAt(r,Vector3.new(o.Position.X,r.Y,o.Position.Z))
end
function f:HealthRatio()
local _,m=self.Game:Character()
return m and m.Health/m.MaxHealth or 0
end
function f:ResumeRatio()
return math.clamp(math.max(self.Settings.ResumePercent,self.Settings.RetreatPercent+5),0,100)/100
end
function f:NeedsRest()
local l=self:HealthRatio()
if l<=0 then
self.Resting=false
elseif l<self.Settings.RetreatPercent/100 then
self.Resting=true
elseif l>=self:ResumeRatio()-0.005 then
self.Resting=false
end
return self.Resting==true
end
function f:QuietSpot(l)
local _,_,o=self.Game:Character()
if not o then
return nil
end
local p={}
for _,r in workspace.Alive.Mobs:GetChildren()do
local s=e.IsAlive(r)and r.HumanoidRootPart
if s and(s.Position-o.Position).Magnitude<400 then
table.insert(p,s.Position)
end
end
local q,r=nil,-math.huge
for _,t in l and{100,160,230}or{0,60,100,160,230}do
for u=1,t==0 and 1 or 12 do
local v=u*math.pi/6
local w=o.Position+Vector3.new(math.cos(v),0,math.sin(v))*t
local x=self.Mover:GroundY(w)
if t==0 or x and math.abs(x-o.Position.Y)<25 then
local y=i
for _,A in p do
y=math.min(y,((A-w)*h).Magnitude)
end
local z=y-t*0.05
if z>r then
q,r=w,z
end
end
end
end
return q
end
function f:Recover(l)
local m=self:QuietSpot()
while m and l()and self:NeedsRest()do
self.Mover:MoveTo(m,l)
m=nil
local n=self:HealthRatio()
while l()and self:NeedsRest()do
task.wait(0.25)
self.Skills:HealIfReady()
local o=self:HealthRatio()
if o<n-0.01 then
m=self:QuietSpot(true)or self:QuietSpot()
break
end
n=o
end
end
end
function f:Kill(l,m)
local n,o=self:Reach()
local p=self.Data:Value("","Equipment","WeaponId")
local q=l:FindFirstChildOfClass("Humanoid")
local r,s=q.Health,os.clock()
local t=self.Game.Player:GetAttribute("AutoAimMode")
if o then
self.Game.Player:SetAttribute("AutoAimMode","Always")
end
self.Mover:Follow(function()
return self:AttackCFrame(l,n)
end)
local u="Stopped"
while m()do
if not self.Game:Character()then
u="Died"
break
elseif q.Health<=0 then
u="Killed"
self.Kills+=1
break
elseif not e.IsAlive(l)then
u="Lost"
break
elseif self:HealthRatio()<self.Settings.RetreatPercent/100 then
u="Hurt"
break
elseif self.Data:Value("","Equipment","WeaponId")~=p then
u="Swapped"
break
end
local v=l.HumanoidRootPart
local w=self.Mover:DistanceTo(v.Position)<=n+math.max(v.Size.X,v.Size.Z)/2+1
if q.Health<r or self.Mover.Breathing or not w and self.Mover:DistanceTo(v.Position)>40 then
r,s=math.min(r,q.Health),os.clock()
elseif os.clock()-s>g then
u="Stuck"
break
end
if self:EnsureWeapon()and w and not self.Mover.Evade and not self.Mover.Breathing then
if not self.Skills:Update(q.Health)then
self.Game:Call(self.Game.Weapon.Use)
end
end
task.wait()
end
if u=="Stopped"and q.Health<=0 then
u="Killed"
self.Kills+=1
end
self.Mover:Stop()
if o then
self.Game.Player:SetAttribute("AutoAimMode",t)
end
return u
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
function d:IsSuitable(n,o)
if not o or o.Kind~="Active"or j[n]or o.Toggle or o.ClientOnly then
return false
elseif o.Held and not o.Lasting then
return false
elseif o.Tree=="Movement"or o.Tree=="Ki"and not o.Heal then
return false
end
return true
end
function d:Options()
local n,o={},{}
for _,q in{"GetOwned","GetUnusable"}do
for _,s in self.Game:Call(self.Game.Skills[q])do
local t=self.Game:Call(self.Game.SkillData.Get,s)
if not o[s]and self:IsSuitable(s,t)then
o[s]=true
table.insert(n,{
Value=s,
Text=t.Name..(q=="GetUnusable"and"  (needs another weapon)"or""),
Detail=("Cooldown %ss | Stamina %d%%%s"):format(tostring(t.Cooldown or 0),
math.round((t.StaminaFree and 0 or t.Stamina or 0)*100),l(t)and" | Heal"or""),
})
end
end
end
table.sort(n,function(p,q)
return p.Text<q.Text
end)
return n
end
function d:IsAllowed(n)
local o=self.Settings.Skills
if#o==0 then
return not k[n]
end
return table.find(o,n)~=nil
end
function d:LeavesReserve(n,o)
if o.StaminaFree then
return true
end
local p=n:GetAttribute("MaxStamina")or 100
local q=(n:GetAttribute("Stamina")or p)/math.max(p,1)
local r=self.Game:Call(function()
return self.Game.SkillData.CostShare(o.Stamina)*self.Game.SkillData.StaminaScale(n)
end)
return q-r>=self.Settings.StaminaReserve/100
end
function d:Next(n)
local o,p=self.Game:Character()
if not o then
return nil
end
local q=p.Health<p.MaxHealth*e
local r,s=nil,-1
for _,u in self.Game:Call(self.Game.Skills.GetOwned)do
local v=self.Game:Call(self.Game.SkillData.Get,u)
if self:IsSuitable(u,v)and self:IsAllowed(u)and(self.RetryAt[u]or 0)<=os.clock()then
local w=l(v)
local x=w and q or not w and not n
local y=v.Lasting and o:GetAttribute("LastingSkill")==u
local z=w and math.huge or v.Cooldown or 0
if x and not y and z>s
and self.Game:Call(self.Game.Skills.GetCooldown,u)<=0
and self.Game:Call(self.Game.Skills.CanAfford,u)
and(w or self:LeavesReserve(o,v))then
r,s=u,z
end
end
end
return r
end
function d:Cast(n)
self.NextCast=os.clock()+f
task.spawn(function()
pcall(self.Game.Call,self.Game,self.Game.Skills.Cast,n)
task.wait(1)
local o=self.Game:Character()
local p=self.Game:Call(self.Game.Skills.GetCooldown,n)>0
or o and o:GetAttribute("LastingSkill")==n
if p then
self.Casts+=1
self.Fails[n]=nil
else
self.Fails[n]=math.min((self.Fails[n]or 0)+1,4)
end
end)
self.RetryAt[n]=os.clock()+2*2^(self.Fails[n]or 0)
end
function d:Update(n)
if not self:Enabled()or os.clock()<self.NextCast or self.Threats:Imminent(g)then
self.WaitingSince=nil
return false
end
local o=self:Next(n<=self:SwingDamage()*i)
if not o then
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
self:Cast(o)
return true
end
function d:HealIfReady()
if self:Enabled()and os.clock()>=self.NextCast and not self.Game:HasState("Unable")then
local n=self:Next(true)
if n then
self:Cast(n)
else
self.NextCast=os.clock()+0.5
end
end
end
function d:SwingDamage()
if os.clock()>=(self.SwingAt or 0)then
self.SwingAt=os.clock()+5
self.Swing=0
for _,o in self.Data:Weapons()do
if o.Equipped then
self.Swing=o.Damage
end
end
end
return self.Swing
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
a["Features/Feature"]=function()
local d=c("Core/World")
local e={}
e.__index=e
function e.extend(f,g)
local h=setmetatable({},{__index=e})
h.__index=h
h.Name=f
h.Priority=g
return h
end
function e.init(f,g,h)
return setmetatable({
App=g,
Settings=h,
Enabled=false,
Run=0,
Status="OFF",
OnChanged=function()end,
},f)
end
function e:SetStatus(g,...)
self.Status=select("#",...)>0 and g:format(...)or g
end
function e:Start()
if self.Enabled then
return
end
self.Enabled=true
self.Run+=1
local g=self.Run
local function h()
return self.Enabled and self.Run==g
end
self:SetStatus("Starting...")
self:OnStart()
self.OnChanged(true)
task.spawn(function()
while h()do
local i,j=pcall(self.Step,self,h)
self:ReleaseBody()
if not i then
warn(("[Ascendia] %s: %s"):format(self.Name,tostring(j)))
self:SetStatus("Error: %s",tostring(j))
j=3
end
local k=os.clock()+(tonumber(j)or 0.1)
repeat
task.wait(0.05)
until os.clock()>=k or not h()
end
end)
end
function e:Stop(g)
if self.Enabled then
self.Enabled=false
self:SetStatus(g or"OFF")
self.OnChanged(false)
end
end
function e:OnStart()end
function e:Step(g)
error("Step is not implemented")
end
function e:TakeBody(g)
if not self.RunsTutorial and self.App.Tutorial:Blocks()then
self:SetStatus(self.App.MainQuest.Enabled and"Waiting for the tutorial to finish"or"Turn on Auto Main Quest to finish the tutorial first")
task.wait(1)
return false
end
if self.App.Body.Holder~=self then
self:SetStatus("Waiting for another feature...")
end
if not self.App.Body:Acquire(self,g)then
return false
end
if self.App.Loot:HasChest()and self.App.Game:Character()then
self:SetStatus("Opening reward chest...")
self.App.Loot:OpenChests(g)
end
return g()
end
function e:UntilChest(g)
return function()
return g()and not self.App.Loot:HasChest()
end
end
function e:ReleaseBody()
if self.App.Body.Holder==self then
self.App.Mover:Stop()
end
self.App.Body:Release(self)
end
function e:MustYield()
return self.App.Body:ShouldYield(self)
end
function e:ReadyToFight(g)
local h=self.App
if not h.Game:Character()then
self:SetStatus("Waiting for respawn...")
task.wait(1)
return false
end
if h.Game.Player.Character:GetAttribute("Mounted")then
self:SetStatus("Dismount first")
task.wait(1)
return false
end
if h.Fighter:NeedsRest()then
self:SetStatus("Low HP, recovering to %d%%...",math.round(h.Fighter:ResumeRatio()*100))
h.Fighter:Recover(function()
return g()and not self:MustYield()
end)
return false
end
return true
end
function e:Hunt(g,h,i)
if not self:ReadyToFight(i)then
return
end
local j=self.App.World:NearestMob(g)
if not j then
self:Patrol(g,h,i)
return
end
return self:Fight(j,h,i)
end
function e:Fight(g,h,i)
local j=self.App
if not self:ReadyToFight(i)or not d.IsAlive(g)then
return
end
self:SetStatus("%s: fighting %s",h,g:GetAttribute("MobType"))
local k=j.Fighter:Kill(g,i)
if k=="Killed"then
j.Loot:CollectDrops(i)
elseif k=="Stuck"then
j.World:Ignore(g,60)
end
return k
end
function e:Patrol(g,h,i)
local j={}
for k in g do
if not self.App.World:BossReady(k)and next(g,next(g))then
continue
end
for _,m in self.App.World:Areas(k)do
table.insert(j,{Mob=k,Position=m,Distance=self.App.World:Distance(m)})
end
end
table.sort(j,function(k,l)
return k.Distance<l.Distance
end)
for _,l in j do
if not i()or self:MustYield()or self.App.World:NearestMob(g)then
return
end
self:SetStatus("%s: searching for %s",h,l.Mob)
self.App.Travel:GoTo(l.Position,0,function()
return i()and not self.App.World:NearestMob(g)
end)
task.wait(0.5)
end
task.wait(1)
end
return e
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
a["Features/AutoQuest"]=function()
local d=c("Features/Feature")
local e=c("Quest/Visitor")
local f=c("Quest/Oasis")
local g=d.extend("Auto Quest",1)
g.Tiers={"F","C","B","A","S"}
g.Goals={"Balanced","XP","Marks"}
local h=24
local i=4
function g.new(j,k)
local self=d.init(g,j,k)
self.Refused={}
self.Uncancellable={}
self.Visitor=e.new(j)
self.Oasis=f.new(j)
return self
end
function g.TierLabel(j,k)
return("%s (%s)"):format(k,j.Game.Quests.Tiers[k].Rarity)
end
function g:LevelLimit()
return self.App.Data:Level()+self.Settings.LevelTolerance
end
function g:Check(k)
local l=k and k.Objective or{}
if l.Kind=="Visit"and l.Spot then
return true
elseif l.Kind~="Defeat"or not l.Mob then
return false,"must be done manually"
elseif not self.App.World:CanReach(l.Mob)then
return false,"location out of reach or behind a closed gate"
end
return true
end
function g:Value(k,l,m)
local n=self.App
local o=n.Game:Call(n.Game.Quests.RewardFor,k,nil,n.Data:Level())
local p=(o.Marks[1]+o.Marks[2])/2
local q=o.Experience+p
if self.Settings.Goal=="XP"then
q=o.Experience
elseif self.Settings.Goal=="Marks"then
q=p
end
local r=n.Game:MobData(l.Objective.Mob)
local s=(r and r.health or 50)/n.Data:Dps()+i
local t=n.Travel:Seconds(m)
+(n.World:AreaDistance(l.Objective.Mob,m)or 0)/n.Mover.Settings.Speed
return q/((l.Objective.Count or 1)*s+t)
end
function g:IsTaken(k,l)
local m=self.App.Data:Value(nil,"Quests","Taken",k)
return m==l or self.Refused[k..l]==true
end
function g:Candidates()
local k=self.App
local l,m=k.Game.Quests,k.Game:Now()
local n={}
local function o(p,q,r,s,t)
local u=l.Definitions[p]
if not table.find(self.Settings.Tiers,u.Tier)
or u.Objective.Kind~="Defeat"
or(u.LevelRequirement or 1)>self:LevelLimit()
or self:IsTaken(p,s)
or not self:Check(u)then
return
end
local v=self:Value(p,u,r)
if not n[p]or v>n[p].Value then
n[p]={
Id=p,
Name=u.Name,
Rank=table.find(g.Tiers,u.Tier),
Value=v,
Board=q,
Position=r,
Window=s,
Giver=t,
}
end
end
for p,q in k.Places:Boards()do
local r,s=l.Window(m),l.MinibossHour(m)
for _,u in l.Offers(r,p)do
o(u,p,q,r)
end
if self.Settings.Minibosses then
for _,u in l.MinibossOffers(s,p)do
o(u,p,q,s)
end
end
end
for _,q in self.Oasis:Offers()do
if self.Settings.Minibosses or not l.Definitions[q.Quest].Miniboss then
o(q.Quest,nil,q.Position,"Oasis"..l.Window(m),q.Giver)
end
end
local p={}
for _,r in n do
table.insert(p,r)
end
table.sort(p,function(q,r)
if q.Rank~=r.Rank then
return q.Rank>r.Rank
end
return q.Value>r.Value
end)
return p
end
function g:Step(k)
if#self.Settings.Tiers==0 then
self:SetStatus("Select at least one rarity")
return 1
end
if not self:TakeBody(k)then
return
end
if not self.App.Game:Character()then
self:SetStatus("Waiting for respawn...")
return 1
end
k=self:UntilChest(k)
local l=self:Plan()
if l.Visit or next(l.Mobs)then
return self:Work(k)
elseif self.Visitor:DaveWaiting()then
self:SetStatus("Talking to Lazy Dave")
self.Visitor:TalkToDave(k)
return 0.5
elseif self:CancelNext(l.Blocked)then
return 0.5
end
return self:TakeBatch(k,l)
end
function g:Plan()
local k=self.App
local l={Visit=nil,Mobs={},Labels={},Blocked={},Slots=0}
local m=math.huge
for n,o in k.Data:ActiveQuests()do
local p=k.Game.Quests.Definitions[n]
local q,r=self:Check(p)
if not(p and p.Outside)then
l.Slots+=1
end
if q and p.Objective.Kind=="Visit"then
local s=k.Mover:DistanceTo(e.Spot(p))
if self.Visitor:Ready(n)and s<m then
l.Visit,m={Id=n,Definition=p},s
end
elseif q then
l.Mobs[p.Objective.Mob]=true
table.insert(l.Labels,("%s %s/%d"):format(p.Name,tostring(o),p.Objective.Count or 1))
else
table.insert(l.Blocked,{
Id=n,
Name=p and p.Name or n,
Reason=r,
CanCancel=p~=nil and not p.Outside,
})
end
end
return l
end
function g:TakeBatch(k,l)
local m=self.App
local n=math.clamp(self.Settings.MaxQuests,1,m.Game.Quests.MaxActive)-l.Slots
if n<=0 then
local o=l.Blocked[1]
self:SetStatus("Quest slots full. %s: %s",o.Name,o.Reason)
return 3
end
if self.Oasis.Available then
local o,p=self.Oasis:Progress()
if self.Oasis:AskNext(function()
self:SetStatus("Asking around the Oasis for quests (%d/%d)",o,p)
return k()and not self:MustYield()
end)then
return 0
end
end
local o=self:Candidates()
if#o==0 then
self:SetStatus("No matching quest. New board in %ds",m.Game.Quests.SecondsLeft(m.Game:Now()))
return 5
end
local p=table.move(o,1,math.min(n,#o),1,{})
table.sort(p,function(q,r)
return m.Mover:DistanceTo(q.Position)<m.Mover:DistanceTo(r.Position)
end)
for _,r in p do
if not k()or self:MustYield()then
return
end
self:SetStatus("Taking quest: %s",r.Name)
if r.Giver or m.Mover:DistanceTo(r.Position)<=h+2 or m.Travel:GoTo(r.Position,h,k)then
local s=r.Giver and self.Oasis:Accept(r.Giver,k)or self:Take(r.Id)
if not s.ok and k()then
self.Refused[r.Id..r.Window]=true
warn("[Ascendia] quest refused:",r.Id,s.message)
end
task.wait(0.4)
end
end
m.Travel:SettleHere(k)
return 0.5
end
function g:Take(k)
local l
for _=1,4 do
l=self.App.Game:Request("Quests",{Action="Take",Id=k})
if l.ok or not tostring(l.message):find("quest board")then
break
end
task.wait(0.7)
end
return l
end
function g:Work(k)
while k()and not self:MustYield()and self.App.Game:Character()do
local l=self:Plan()
if l.Visit then
self:SetStatus("%s: heading to %s",l.Visit.Definition.Name,l.Visit.Definition.Objective.Label or"location")
self.Visitor:Complete(l.Visit.Id,l.Visit.Definition,k)
elseif next(l.Mobs)then
self:Hunt(l.Mobs,table.concat(l.Labels,", "),k)
else
return 0.1
end
end
end
function g:CancelNext(k)
if not self.Settings.CancelBlocked then
return false
end
for _,m in k do
if m.CanCancel and not self.Uncancellable[m.Id]then
self:SetStatus("Cancelling %s (%s)",m.Name,m.Reason)
if self.App.Game:Request("Quests",{Action="Abandon",Id=m.Id}).ok then
return true
end
self.Uncancellable[m.Id]=true
end
end
return false
end
function g:CancelAll()
for k in self.App.Data:ActiveQuests()do
self.App.Game:Request("Quests",{Action="Abandon",Id=k})
end
end
return g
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
local d=game:GetService("VirtualInputManager")
local e=game:GetService("PathfindingService")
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
local p=self.App.Game.Player:GetAttribute(n)
local q=Enum.KeyCode[typeof(p)=="string"and p~=""and p or o]
d:SendKeyEvent(true,q,false,game)
task.wait(0.05)
d:SendKeyEvent(false,q,false,game)
end
function g:Sprint(_,o)
local p,q,r=self.App.Game:Character()
local s=e:CreatePath()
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
Text=("%s  Lv %d%s"):format(j.displayName or i.Name,j.level,(j.boss or j.miniboss)and"  [Boss]"or""),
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
function e:Targets()
local g=self.App.World
local h,i,j={},"Selected mobs are out of reach",math.huge
for _,l in self.Settings.Mobs do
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
if#self.Settings.Mobs==0 then
self:SetStatus("Select mobs to farm")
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
if self:Hunt(i,k,self:UntilChest(g))=="Killed"then
self.Count+=1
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
local l=3
local m=15
function f.new(n,o)
return f.init(f,n,o)
end
function f.init(n,o,p)
local self=d.init(n,o,p)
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
function f:Wants(o)
return table.find(self.Settings.Bosses,o)~=nil
end
function f:BossStatus()
local o={}
for _,q in self.Bosses do
local r,s=self.App.World:BossReady(q)
table.insert(o,("%s: %s"):format(q,r and"alive"or("respawns in %ds"):format(s)))
end
if self.GateMessage then
table.insert(o,"World Gate: "..self.GateMessage)
end
return table.concat(o,"  |  ")
end
function f:IsTarget(o)
local p=o:GetAttribute("MobType")
return self:Wants(p)or table.find(self.Settings.Enemies,p)~=nil
end
function f:NearbyEnemy()
local o,p=self.App.World,self.App.World:Origin()
self.Sight.FilterDescendantsInstances={workspace:FindFirstChild(self.App.Tower.Folder)}
local q,r=nil,math.huge
for _,t in workspace.Alive.Mobs:GetChildren()do
local u=self:Wants(t:GetAttribute("MobType"))
if self:IsTarget(t)and e.IsAlive(t)and not o:IsIgnored(t)then
local v=t.HumanoidRootPart.Position-p
local w=v.Magnitude
if w<math.min(r,u and h or g)
and math.abs(v.Y)<i
and(u or not(o.Settings.AvoidContested and o:IsContested(t))
and not workspace:Raycast(p,v,self.Sight))then
q,r=t,w
end
end
end
return q
end
function f:Step(o)
if(workspace:GetAttribute("Floor")or 1)~=self.Floor then
self:Stop("No supported tower on this floor")
return
elseif#self.Settings.Bosses==0 then
self:SetStatus("Select at least one boss")
return 1
elseif not self:TakeBody(o)then
return
end
while o()and not self:MustYield()and#self.Settings.Bosses>0 do
self:Advance(o)
task.wait(0.1)
end
end
function f:Advance(o)
local p,q=self.App,self.Settings.KillLimit
if not p.Game:Character()then
self:SetStatus("Waiting for respawn...")
task.wait(1)
elseif q>0 and self.Count>=q then
self:Stop(("Done: %d boss kills"):format(self.Count))
elseif not self:ReadyToFight(o)then
return
elseif not p.Tower:Inside()then
self:SetStatus("Heading to the tower")
self:Door(p.Travel:GoTo(p.Tower.Gate,8,o)and p.Tower:Enter(o),o)
else
local r=self:NearbyEnemy()
if r then
self:Engage(r,o)
else
self:Travel(o)
end
end
end
function f:Engage(o,p)
local q=o:GetAttribute("MobType")
local r=self:Fight(o,("Tower, %d boss kills"):format(self.Count),p)
if r=="Killed"and self:Wants(q)then
self.Count+=1
if q==self.FinalBoss and self:CanAttune()then
self:AttuneGate(p)
end
end
end
function f:Door(o,p)
if o then
self.DoorFails=0
elseif p()and(self.App.Tower.Notice or""):find("Come back in",1,true)then
self:SetStatus("%s",self.App.Tower.Notice)
local q=os.clock()+m
while p()and os.clock()<q do
task.wait(0.2)
end
elseif p()and self.App.Game:Character()then
self.DoorFails+=1
if self.DoorFails>=k then
self:Stop("Door did not open: "..(self.App.Tower.Notice or"no response"))
end
task.wait(2)
end
end
function f:Travel(o)
local p=self.App
local q=p.Tower
local r,s=p.World:BossReady("Vorgath")
local t,u=p.World:BossReady("Bramwell")
local v,w=self:Wants("Vorgath"),self:Wants("Bramwell")
local function x()
return o()and not self:NearbyEnemy()and not p.Loot:HasChest()
end
if p.Loot:HasChest()then
p.Loot:OpenChests(o)
elseif q:InLower()then
if not w or v and r and not t and u>j then
self:SetStatus("Going back up for Vorgath")
q:GoUp(x)
return
end
local y=p.World:FindBoss("Bramwell"):GetAttribute("Position")
self:SetStatus(t and"Heading to Bramwell"or("Bramwell respawns in %ds"):format(u))
q:Walk(t and y or y+Vector3.new(0,0,78),x)
elseif v and(r or not w)then
self:SetStatus(r and"Heading to Vorgath"or("Vorgath respawns in %ds"):format(s))
q:Walk(p.World:FindBoss("Vorgath"):GetAttribute("Position"),x)
else
self:SetStatus("Heading to the lower halls")
local y=q:GoDown(x)
if y or x()then
self:Door(y,o)
end
end
end
function f:ReachGate(o)
local p=self.App
local q=p.Tower:Map()
local r=q and q:FindFirstChild("WorldGateBeacon",true)
local s=p.World:FindBoss(self.FinalBoss):GetAttribute("Position")
return r~=nil and p.Mover:MoveTo(s,o)
and p.Mover:MoveTo(r:GetPivot().Position+Vector3.new(0,0,14),o)
end
function f:CanAttune()
return self.Settings.AttuneGate and self.GateTries<l
and not self.App.Travel:Attuned(self.WorldGate)
and self.App.Data:Value(false,"Defeated",self.FinalBoss)==true
end
function f:AttuneGate(o)
local p=self.App
self:SetStatus("Attuning the World Gate")
self.GateTries+=1
if not self:ReachGate(o)then
self.GateMessage="could not reach it"
return
end
task.wait(0.5)
local q=p.Game:Request("Beacons",{Action="Attune",Id=self.WorldGate})
if q.ok then
self.GateMessage=nil
p.Quest.Visitor:WaitScene(o)
else
self.GateTries=l
self.GateMessage=tostring(q.message or"refused by the server")
end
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
local g={[2]="Skaldris",[3]="Duneworm"}
local h=90
local i=60
function f.new(j,k)
local self=d.init(f,j,k)
self.Boss=g[workspace:GetAttribute("Floor")or 1]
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
return self.Boss
end
return("%s, reward damage %d/%d"):format(self.Boss,self.Damage,self.Required)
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
self:SetStatus("%s is not here. Next spawn roll in %s",self.Boss,self:NextRoll())
return 2
elseif n and n:GetAttribute("Asleep")then
self:SetStatus("%s is here but asleep. Joining when it wakes",self.Boss)
return 1
elseif n and self.App.World:IsIgnored(n)then
self:SetStatus("Could not damage %s, retrying soon",self.Boss)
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
self:SetStatus("Heading to %s",self.Boss)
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
Combat="rbxassetid://10734975486",
Equip="rbxassetid://10734951847",
Craft="rbxassetid://10723405360",
Upgrade="rbxassetid://10709768939",
Merge="rbxassetid://10734909540",
Dismantle="rbxassetid://10747362241",
Reroll="rbxassetid://10734933222",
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
local q=c("Core/Performance")
local r=c("Core/Codes")
local s=c("Core/Support")
local t=c("Core/Tower")
local u=c("Core/Sanctuary")
local v=c("Combat/Threats")
local w=c("Combat/Fighter")
local x=c("Combat/SkillUser")
local y=c("Combat/Loot")
local z=c("Features/AutoQuest")
local A=c("Features/AutoCraft")
local B=c("Features/AutoEquip")
local C=c("Features/AutoMainQuest")
local D=c("Features/AutoBeacon")
local E=c("Quest/Tutorial")
local F=c("Features/AutoFarm")
local G=c("Features/AutoTower")
local H=c("Features/AutoSanctuary")
local I=c("Features/AutoWorldBoss")
local J=c("Features/ForgeFeature")
local K=c("Features/AutoUpgrade")
local L=c("Features/AutoMerge")
local M=c("Features/AutoDismantle")
local N=c("Features/AutoReroll")
local O=c("UI/Window")
local P=getgenv()
if P.AscendiaOnline then
P.AscendiaOnline:Destroy()
end
local Q={}
Q.__index=Q
function Q.new()
local self=setmetatable({Running=true},Q)
self.Config=f.new()
self.CombatSettings=self.Config:Section("Combat",{
Mode=v.Modes[1],Speed=45,RetreatPercent=35,ResumePercent=95,
AttackStyle=x.Styles[1],Skills={},StaminaReserve=20,AvoidContested=true,
})
self.Game=d.new()
self.Data=e.new(self.Game)
self.Body=g.new()
self.Mover=h.new(self.Game,self.CombatSettings)
self.Arena=(workspace:GetAttribute("Floor")==3 and n or m).new(self.Game,self.Mover)
self.Breath=o.new(self.Game,self.Body,self.Mover)
local S=workspace:GetAttribute("Floor")==2
self.Tower=(S and u or t).new(self.Game,self.Mover)
self.Gates=k.new(self.Game)
self.World=i.new(self.Game,self.CombatSettings,self.Arena,self.Tower,self.Gates)
self.Places=j.new(self.Game,self.Config,self.Gates)
self.Travel=l.new(self.Game,self.Data,self.Mover,self.World,self.Places,
self.Config:Section("Travel",{FastTravel=true,AutoHome=true}))
self.Threats=v.new(self.Game,self.Mover,self.CombatSettings)
self.SkillUser=x.new(self.Game,self.Data,self.Threats,self.CombatSettings)
self.Fighter=w.new(self.Game,self.Data,self.Mover,self.CombatSettings,self.SkillUser)
self.Loot=y.new(self.Game,self.Mover,self.Travel)
self.Quest=z.new(self,self.Config:Section("Quest",{
Tiers={"F","C"},MaxQuests=3,Goal=z.Goals[1],
LevelTolerance=0,Minibosses=false,CancelBlocked=false,
}))
self.Craft=A.new(self,self.Config:Section("Craft",{
Items={},Amount=1,BuyMaterials=true,FarmBosses=false,LevelTolerance=0,
}))
self.Upgrade=K.new(self,self.Config:Section("Upgrade",{
Weapons={},Attempts=1,TargetLevel=5,KeepMarks=0,
}))
self.Merge=L.new(self,self.Config:Section("Merge",{Weapons={},Times=1,TargetMerge=2}))
self.Dismantle=M.new(self,self.Config:Section("Dismantle",{
Weapons={},Rarities={},MaxQuality=50,MaxLevel=0,Times=1,KeepMarks=0,
}))
self.Reroll=N.new(self,self.Config:Section("Reroll",{
Weapons={},Attempts=1,TargetQuality=90,KeepCrowns=0,
}))
self.Equip=B.new(self,self.Config:Section("Equip",{
Weapon=true,Armor=true,Accessories=true,
Classes={},AllowBows=false,AccessoryGoal=B.AccessoryGoals[1],
}))
f.Choice(self.CombatSettings,"Mode",v.Modes)
f.Choice(self.CombatSettings,"AttackStyle",x.Styles)
f.Choice(self.Quest.Settings,"Goal",z.Goals)
f.Choice(self.Equip.Settings,"AccessoryGoal",B.AccessoryGoals)
self.Tutorial=E.new(self)
self.MainQuest=C.new(self,{})
self.Beacon=D.new(self,{})
self.Farm=F.new(self,self.Config:Section("Farm",{Mobs={},KillLimit=0}))
local T=S and H or G
self.TowerRun=T.new(self,self.Config:Section(S and"Sanctuary"or"Tower",{
Bosses=table.clone(T.Bosses),Enemies=table.clone(T.Enemies),KillLimit=0,AttuneGate=false,
}))
self.WorldBoss=I.new(self,self.Config:Section("WorldBoss",{MinLevel=60,LeaveWhenCredited=false}))
self.Features={self.WorldBoss,self.TowerRun,self.Farm,self.MainQuest,self.Beacon,self.Equip,self.Quest,self.Craft,self.Upgrade,self.Merge,self.Dismantle,self.Reroll}
self.Session=p.new(self.Game,self.Config:Section("Session",{Resume=true}),function()
return self:Capture()
end)
self.Codes=r.new(self.Game,self.Data,self.Config:Section("Codes",{Auto=false,IncludeBoosts=false,Expired={}}),function()
self.Config:Save()
end)
self.Performance=q.new(self.Config:Section("Performance",{
LimitFps=false,MaxFps=30,HideEffects=false,NoShadows=false,
SimpleMaterials=false,HideTextures=false,NoRendering=false,
}))
self:BuildWindow()
self.Performance:Apply()
return self
end
function Q:Capture()
local S={}
for _,U in{self.WorldBoss,self.TowerRun,self.Farm,self.MainQuest,self.Beacon,self.Equip,self.Quest}do
if U.Enabled then
table.insert(S,U.Name)
end
end
return{Features=S,Parry=self.Threats.Enabled,FarmCount=self.Farm.Count or 0,TowerCount=self.TowerRun.Count or 0}
end
function Q:Resume(S)
if S.Parry then
self.Threats:SetEnabled(true)
self.RenderParry(true)
end
for _,U in self.Features do
if table.find(S.Features,U.Name)then
U:Start()
end
end
if self.Farm.Enabled then
self.Farm.Count=S.FarmCount
end
if self.TowerRun.Enabled then
self.TowerRun.Count=S.TowerCount
end
end
local function R(S,T)
return function()
local U={}
for _,W in S do
table.insert(U,{Value=W,Text=T and T(W)or W})
end
return U
end
end
function Q:FeatureSwitch(T)
T.OnChanged=self.Window:Switch(T.Name,false,function(U)
if U then
T:Start()
else
T:Stop()
end
end)
self.Window:Status(function()
return"Status: "..T.Status
end)
end
function Q:BossTimers()
local T={}
for _,V in self.World:Bosses()do
local W=self.Game:MobData(V.Id)
table.insert(T,("%s Lv %d: %s"):format(W and W.displayName or V.Id,V.Level,
V.Ready and"alive"or V.Seconds>0 and("respawns in %ds"):format(V.Seconds)or"not here"))
end
return#T>0 and table.concat(T,"\n")or"No boss in reach"
end
function Q:BuildTowerPage(T)
self:FeatureSwitch(self.TowerRun)
T:Status(function()
return self.TowerRun:BossStatus()
end)
local U=self.TowerRun.Settings
local function V(W)
local X=self.Game:MobData(W)
return("%s  Lv %d"):format(X.displayName or W,X.level or 0)
end
T:Dropdown("Bosses",U,"Bosses",R(self.TowerRun.Bosses,V),true)
T:Dropdown("Also fight",U,"Enemies",R(self.TowerRun.Enemies,V),true)
T:Number("Stop after boss kills (0 = never)",U,"KillLimit",0,100000)
T:Toggle("Attune World Gate after "..self.TowerRun.FinalBoss,U,"AttuneGate")
end
function Q:BuildWindow()
local T=O.new("Ascendia Online",function()
self:Destroy()
end,function()
self.Config:Save()
self.Performance:Apply()
end)
self.Window=T
local function U()
return J.WeaponOptions(self)
end
T:Page("Quest")
self:FeatureSwitch(self.MainQuest)
self:FeatureSwitch(self.Quest)
local V=self.Quest.Settings
T:Dropdown("Quest rarity",V,"Tiers",R(z.Tiers,function(W)
return z.TierLabel(self,W)
end),true)
T:Dropdown("Best value by",V,"Goal",R(z.Goals))
T:Number("Quests at once",V,"MaxQuests",1,3)
T:Number("Levels above mine",V,"LevelTolerance",0,50)
T:Toggle("Include miniboss quests",V,"Minibosses")
T:Toggle("Cancel impossible quests",V,"CancelBlocked")
T:Button("Active quests","Cancel all",function()
self.Quest:CancelAll()
end,true)
T:Title("Travel")
self:FeatureSwitch(self.Beacon)
T:Toggle("Fast travel (free trips only)",self.Travel.Settings,"FastTravel")
T:Toggle("Set spawn at quest beacon",self.Travel.Settings,"AutoHome")
T:Page("Farm")
self:FeatureSwitch(self.Farm)
local W=self.Farm.Settings
T:Dropdown("Mobs",W,"Mobs",function()
return F.Options(self)
end,true)
T:Number("Stop after kills (0 = never)",W,"KillLimit",0,100000)
T:Title("World boss")
self:FeatureSwitch(self.WorldBoss)
T:Number("Join from my level",self.WorldBoss.Settings,"MinLevel",1,200)
T:Toggle("Leave once reward is secured",self.WorldBoss.Settings,"LeaveWhenCredited")
T:Title("Boss timers")
T:Status(function()
return self:BossTimers()
end)
T:Page("Tower")
if workspace:GetAttribute("Floor")==3 then
T:Status(function()
return"The Last Sun Dungeon (Lv 145+) and the Hades Dungeon (Lv 164+) are not automated yet."
end)
else
self:BuildTowerPage(T)
end
T:Page("Combat")
local X=self.CombatSettings
self.RenderParry=T:Switch("Auto Parry / Evade",false,function(Y)
self.Threats:SetEnabled(Y)
end)
T:Status(function()
return("Parries: %d  |  Evades: %d  |  Skills: %d  |  Kills: %d"):format(
self.Threats.Parries,self.Threats.Evades,self.SkillUser.Casts,self.Fighter.Kills)
end)
T:Dropdown("Attack style",X,"AttackStyle",R(x.Styles))
T:Dropdown("Skills to use",X,"Skills",function()
return self.SkillUser:Options()
end,true,"All")
T:Number("Keep stamina for parry %",X,"StaminaReserve",0,90)
T:Dropdown("Defense mode",X,"Mode",R(v.Modes))
T:Number("Move speed",X,"Speed",16,120)
T:Number("Retreat below HP %",X,"RetreatPercent",0,80)
T:Number("Resume at HP %",X,"ResumePercent",40,100)
T:Toggle("Avoid other players' mobs",X,"AvoidContested")
T:Page("Equip")
self:FeatureSwitch(self.Equip)
local Y=self.Equip.Settings
T:Toggle("Weapon",Y,"Weapon")
T:Toggle("Armor",Y,"Armor")
T:Toggle("Accessories",Y,"Accessories")
T:Dropdown("Weapon types",Y,"Classes",function()
return B.ClassOptions(self)
end,true,"All")
T:Toggle("Allow bows (needs arrows)",Y,"AllowBows")
T:Dropdown("Accessory priority",Y,"AccessoryGoal",R(B.AccessoryGoals))
T:Page("Craft")
self:FeatureSwitch(self.Craft)
local Z=self.Craft.Settings
T:Dropdown("Items",Z,"Items",function()
return A.Options(self)
end,true)
T:Number("Amount per item",Z,"Amount",1,100)
T:Toggle("Buy materials at merchant",Z,"BuyMaterials")
T:Toggle("Allow boss farming",Z,"FarmBosses")
T:Number("Mob levels above mine",Z,"LevelTolerance",0,50)
T:Page("Upgrade")
self:FeatureSwitch(self.Upgrade)
local aa=self.Upgrade.Settings
T:Dropdown("Weapons",aa,"Weapons",U,true)
T:Number("Attempts per weapon",aa,"Attempts",1,500)
T:Number("Stop at level +",aa,"TargetLevel",1,self.Game.Upgrades.MaxLevel)
T:Number("Keep at least (Marks)",aa,"KeepMarks",0,10000000)
T:Page("Merge")
self:FeatureSwitch(self.Merge)
local ab=self.Merge.Settings
T:Dropdown("Base weapons",ab,"Weapons",U,true)
T:Number("Number of merges",ab,"Times",1,100)
T:Number("Stop at merge tier",ab,"TargetMerge",1,self.Game.Upgrades.MaxMerge)
T:Page("Dismantle")
self:FeatureSwitch(self.Dismantle)
local ac=self.Dismantle.Settings
T:Status(function()
return"Permanent! Will destroy: "..self.Dismantle:Preview()
end)
T:Dropdown("Specific weapons",ac,"Weapons",U,true)
T:Dropdown("Or by rarity",ac,"Rarities",R(self.Game.Rarities.Order),true)
T:Number("By rarity: max quality %",ac,"MaxQuality",0,100)
T:Number("By rarity: max level +",ac,"MaxLevel",0,20)
T:Number("How many",ac,"Times",1,500)
T:Number("Keep at least (Marks)",ac,"KeepMarks",0,10000000)
T:Page("Reroll")
self:FeatureSwitch(self.Reroll)
local ad=self.Reroll.Settings
T:Dropdown("Weapons",ad,"Weapons",U,true)
T:Number("Attempts per weapon",ad,"Attempts",1,500)
T:Number("Target quality %",ad,"TargetQuality",1,100)
T:Number("Keep at least (Crowns)",ad,"KeepCrowns",0,1000000)
T:Page("Codes")
local ae=self.Codes
T:Toggle("Redeem new codes automatically",ae.Settings,"Auto")
T:Toggle("Include timed boosts (start at once)",ae.Settings,"IncludeBoosts")
T:Button("Unused codes","Redeem all",function()
task.spawn(ae.RedeemAll,ae)
end)
T:Status(function()
return ae:Status()
end)
T:Page("Performance")
local af=self.Performance
T:Status(function()
return af:Status()
end)
T:Toggle("Limit FPS",af.Settings,"LimitFps")
T:Number("Max FPS",af.Settings,"MaxFps",15,120)
T:Toggle("Hide effects and particles",af.Settings,"HideEffects")
T:Toggle("No shadows and lights",af.Settings,"NoShadows")
T:Toggle("Plain materials",af.Settings,"SimpleMaterials")
T:Toggle("Hide textures and decals",af.Settings,"HideTextures")
T:Toggle("Turn off 3D view (for AFK)",af.Settings,"NoRendering")
T:Page("Session")
T:Status(s.Status)
local ag=self.Session
local ah=T:Switch("Anti AFK (rejoin before idle kick)",ag:AntiAfk(),function(ah)
ag:SetAntiAfk(ah)
end)
T:Connect(self.Game.Player:GetAttributeChangedSignal("AutoRejoin"),function()
ah(ag:AntiAfk())
end)
T:Toggle("Resume features after rejoin",ag.Settings,"Resume")
T:Status(function()
return"Status: "..ag:Status()
end)
task.spawn(function()
while self.Running do
T:Refresh()
task.wait(0.3)
end
end)
end
function Q:Destroy()
if not self.Running then
return
end
self.Running=false
for _,U in self.Features do
U:Stop()
end
self.WorldBoss:Destroy()
self.Threats:Destroy()
self.Breath:Destroy()
self.Session:Destroy()
self.Performance:Destroy()
self.Codes:Destroy()
self.Tower:Destroy()
self.Loot:Destroy()
self.Mover:Destroy()
self.Window:Destroy()
P.AscendiaOnline=nil
end
local S,T=pcall(Q.new)
if not S then
s.Notify("Could not start: "..tostring(T))
return
end
P.AscendiaOnline=T
if P.AscendiaResume then
P.AscendiaOnline:Resume(P.AscendiaResume)
P.AscendiaResume=nil
end
print("[Ascendia] ready")
end
c("Main")
