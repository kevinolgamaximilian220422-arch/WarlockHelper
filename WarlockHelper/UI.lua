
local f=CreateFrame("Frame","WarlockHelperFrame",UIParent,"BasicFrameTemplateWithInset")
f:SetSize(400,420)
f:SetPoint("CENTER")

f:SetMovable(true)
f:EnableMouse(true)
f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart", function(self) self:StartMoving() end)
f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
f:Hide()

local title=f:CreateFontString(nil,"OVERLAY","GameFontHighlight")
title:ClearAllPoints()
title:SetPoint("TOP", f, "TOP", 0, -6)
title:SetText("WarlockHelper")

local autoText=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
autoText:ClearAllPoints()
autoText:SetPoint("TOP", f, "TOP", -18, -45)

local function UpdateShard()
 local cur=WH_GetShardCount()
 local max=WarlockHelperDB.maxShards or 12
 local color=(cur>max) and "|cffff4040" or "|cff40ff40"
 autoText:SetText("Soulshard Auto Delete: "..color..cur.."|r / "..max)
end

local cb=CreateFrame("CheckButton",nil,f,"UICheckButtonTemplate")
cb.text=cb:CreateFontString(nil,"OVERLAY","GameFontNormal")
cb.text:SetText("")
cb:ClearAllPoints()
cb:SetPoint("LEFT",autoText,"RIGHT",8,0)
cb:SetChecked(WarlockHelperDB.autoDelete)
cb:SetScript("OnClick",function(self) WarlockHelperDB.autoDelete=self:GetChecked() end)

local s=CreateFrame("Slider","WHShardSlider",f,"OptionsSliderTemplate")

local bg=s:CreateTexture(nil,"BACKGROUND")
bg:SetPoint("TOPLEFT",-5,-2)
bg:SetPoint("BOTTOMRIGHT",5,2)
bg:SetColorTexture(0.08,0.08,0.08,0.9)

local border=s:CreateTexture(nil,"BORDER")
border:SetPoint("TOPLEFT",-3,3)
border:SetPoint("BOTTOMRIGHT",3,-3)
border:SetColorTexture(0.75,0.60,0.15,1)
s:SetPoint("TOP",0,-82)
s:SetWidth(260)
s:SetMinMaxValues(1,50)
s:SetValue(WarlockHelperDB.maxShards or 12)
_G[s:GetName().."Low"]:SetText("1")
_G[s:GetName().."Low"]:ClearAllPoints()
_G[s:GetName().."Low"]:SetPoint("TOPLEFT", s, "BOTTOMLEFT", 0, -10)
_G[s:GetName().."Low"]:SetTextColor(1,0.82,0,1)
_G[s:GetName().."High"]:SetText("50")
_G[s:GetName().."High"]:ClearAllPoints()
_G[s:GetName().."High"]:SetPoint("TOPRIGHT", s, "BOTTOMRIGHT", 0, -10)
_G[s:GetName().."High"]:SetTextColor(1,0.82,0,1)
_G[s:GetName().."Text"]:SetText("")
local r={s:GetRegions()}
if r[6] and r[6].SetVertexColor then
    r[6]:SetVertexColor(0.08,0.08,0.08,1)
end


local sliderBorder = CreateFrame("Frame", nil, s, BackdropTemplateMixin and "BackdropTemplate")
sliderBorder:SetPoint("TOPLEFT", -6, 6)
sliderBorder:SetPoint("BOTTOMRIGHT", 6, -6)
if sliderBorder.SetBackdrop then
 sliderBorder:SetBackdrop({
   edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
   edgeSize = 12,
 })
end

local valueBox=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
valueBox:SetPoint("LEFT",s,"RIGHT",25,0)
valueBox:SetText("")
valueBox:Hide()
s:SetScript("OnValueChanged",function(self,v)
 v=math.floor(v)
 WarlockHelperDB.maxShards=v
 
 _G[self:GetName().."Text"]:SetText("")
 UpdateShard()
end)

local b1=CreateFrame("Button",nil,f,"UIPanelButtonTemplate")
b1:SetSize(110,24)
b1:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 18, 28)
b1:SetText("Create Drain Macro")
b1:GetFontString():SetFontObject(GameFontNormalSmall)
b1:SetScript("OnClick",WH_CreateDrainMacro)

local b2=CreateFrame("Button",nil,f,"UIPanelButtonTemplate")
b2:SetSize(110,24)
b2:SetPoint("LEFT", b1, "RIGHT", 12, 0)
b2:SetText("Create Summon Macro")
b2:GetFontString():SetFontObject(GameFontNormalSmall)
b2:SetScript("OnClick",WH_CreateSummonMacro)

local b3=CreateFrame("Button",nil,f,"UIPanelButtonTemplate")
b3:SetSize(110,24)
b3:SetPoint("LEFT", b2, "RIGHT", 12, 0)
b3:SetText("Create Soulstone Macro")
b3:GetFontString():SetFontObject(GameFontNormalSmall)
b3:SetScript("OnClick",WH_CreateSoulstoneMacro)

f:SetScript("OnShow",UpdateShard)

WHSummonFrame=CreateFrame("Frame","WHSummonFrame",UIParent,"BasicFrameTemplateWithInset")
WHSummonFrame:SetSize(300,300)
WHSummonFrame:SetPoint("CENTER",300,0)
WHSummonFrame:SetMovable(true)
WHSummonFrame:EnableMouse(true)
WHSummonFrame:RegisterForDrag("LeftButton")
WHSummonFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
WHSummonFrame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
WHSummonFrame:Hide()

local st=WHSummonFrame:CreateFontString(nil,"OVERLAY","GameFontHighlight")
st:SetPoint("TOP",0,-10)
local help=WHSummonFrame:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
help:SetPoint("TOP",0,-28)
help:SetText("Left Click = Summoned | Right Click = Remove")

local rows={}
function WH_RefreshSummons()
 local count=0
 for _ in pairs(WarlockHelperDB.summons or {}) do count=count+1 end
 st:SetText("Summon Queue ("..count..")")

 for _,r in ipairs(rows) do r:Hide() end
 local i=1
 for name,state in pairs(WarlockHelperDB.summons or {}) do
  local r=rows[i] or CreateFrame("Button",nil,WHSummonFrame,"UIPanelButtonTemplate")
  rows[i]=r
  local icon="|cffff4040✖|r"
  if state=="done" then icon="|cff40ff40✔|r" end
  r:SetSize(230,22)
  r:SetPoint("TOP",0,-30-(i*26))
  r:SetText(icon.." "..name)
  r:RegisterForClicks("LeftButtonUp","RightButtonUp")
  r:SetScript("OnClick",function(_,btn)
   if btn=="RightButton" then
     WarlockHelperDB.summons[name]=nil
   else
     local s=WarlockHelperDB.summons[name]
     if s=="done" then s="open" else s="done" end
     WarlockHelperDB.summons[name]=s
   end
   WH_RefreshSummons()
  end)
  r:Show()
  i=i+1
 end
end


local openQueueBtn=CreateFrame("Button",nil,WHSummonFrame,"UIPanelButtonTemplate")
openQueueBtn:SetSize(140,24)
openQueueBtn:SetPoint("BOTTOMLEFT",10,10)
openQueueBtn:SetText("Open Summon Queue")

local clearQueueBtn=CreateFrame("Button",nil,WHSummonFrame,"UIPanelButtonTemplate")
clearQueueBtn:SetSize(120,24)
clearQueueBtn:SetPoint("BOTTOMRIGHT",-10,10)
clearQueueBtn:SetText("Clear Queue")
clearQueueBtn:SetScript("OnClick",function()
 WarlockHelperDB.summons={}
 if WH_RefreshSummons then WH_RefreshSummons() end
end)
