WarlockHelperDB = WarlockHelperDB or {}
WarlockHelperDB.maxShards = WarlockHelperDB.maxShards or 12
WarlockHelperDB.autoDelete = WarlockHelperDB.autoDelete or false
WarlockHelperDB.summons = WarlockHelperDB.summons or {}


function WH_GetShardCount()
 return GetItemCount(6265) or 0
end

function WH_DeleteShard()
 if not DelItem then return end
 for bag=0,4 do
  local slots=C_Container.GetContainerNumSlots(bag)
  for slot=slots,1,-1 do
   if C_Container.GetContainerItemID(bag,slot)==6265 then
    C_Container.PickupContainerItem(bag,slot)
    DelItem:Click()
    return
   end
  end
 end
end

local function CreateOrUpdateMacro(name,icon,text)
 local i=GetMacroIndexByName(name)
 if i and i>0 then EditMacro(i,name,icon,text) else CreateMacro(name,icon,text,true) end
end

function WH_CreateDrainMacro()
 local t='#showtooltip Seelendieb\n/cast [@mouseover,exists,nodead,harm,nochanneling:Seelendieb][nochanneling:Seelendieb] Seelendieb\n/run if WarlockHelperDB.autoDelete and GetItemCount(6265)>(WarlockHelperDB.maxShards or 12) then WH_DeleteShard() end'
 CreateOrUpdateMacro("WH_DrainSoul","Spell_Shadow_Haunting",t)
end

function WH_CreateSummonMacro()
 local t='#showtooltip\n/cast Ritual der Beschwörung'
 CreateOrUpdateMacro("WH_Summon","Spell_Shadow_Twilight",t)
end


function WH_CreateSoulstoneMacro()
 local t='#showtooltip Seelenstein herstellen\n/cast Seelenstein herstellen'
 CreateOrUpdateMacro("WH_Soulstone","INV_Misc_Orb_04",t)
end

local function AddRequest(player,msg)
 local m=(msg or ""):lower()
 if m:find("123",1,true) or m:find("summ",1,true) or m=="1" or m:find("sum",1,true) or m:find("inv",1,true) then
    WarlockHelperDB.summons = WarlockHelperDB.summons or {}
    if not WarlockHelperDB.summons[player] then
      WarlockHelperDB.summons[player]="open"
    end
    if WHSummonFrame then WHSummonFrame:Show() end
    if WH_RefreshSummons then WH_RefreshSummons() end
 end
end

local f=CreateFrame("Frame")
for _,e in ipairs({
 "CHAT_MSG_WHISPER","CHAT_MSG_PARTY","CHAT_MSG_PARTY_LEADER",
 "CHAT_MSG_RAID","CHAT_MSG_RAID_LEADER","CHAT_MSG_SAY","CHAT_MSG_YELL"
}) do f:RegisterEvent(e) end

f:SetScript("OnEvent", function(...)
 local msg=select(3,...)
 local sender=select(4,...)
 sender=(sender or ""):match("^[^-]+") or sender
 if msg and sender then AddRequest(sender,msg) end
end)

SLASH_WARLOCKHELPER1="/wh"
SlashCmdList.WARLOCKHELPER=function()
 if WarlockHelperFrame:IsShown() then WarlockHelperFrame:Hide() else WarlockHelperFrame:Show() end
end
