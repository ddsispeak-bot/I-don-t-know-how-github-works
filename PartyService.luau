local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Players = game:GetService("Players")

local TableHelper = require(ReplicatedStorage.Modules.Shared.TableHelper)

local PartyService = {}

PartyService.ActiveParties = {}

local Invites = {}

local InvitesOnCooldown = {}

--[[ function PartyService:Init()
	
	Players.PlayerAdded:Connect(function(Player)
		
		Invites[Player] = {}

		InvitesOnCooldown[Player] = {}
		
	end)
	
	Players.PlayerRemoving:Connect(function(Player)
		
		
		
	end)
	
end ]]

function PartyService:GetParties()
	
	local PartyTable = {}
	
	for _, Table in pairs(PartyService.ActiveParties) do

		local Copy = TableHelper.DeepCopy(Table)
		
		table.insert(PartyTable, Copy)

	end
	
	return PartyTable
	
end

function PartyService:Invite(Inviter: Player, Invitee: Player)
	
	assert(Inviter ~= Invitee, "You cannot invite yourself to a party.")
	
	local InviteTable = Invites[Invitee]
	
	if not InviteTable then
		
		InviteTable = {}
		
		Invites[Invitee] = InviteTable	
		
	end
	
	local InviteCooldownTable = InvitesOnCooldown[Invitee]
	
	if not InviteCooldownTable then
		
		InviteCooldownTable = {}
		
		InvitesOnCooldown[Invitee] = InviteCooldownTable
		
	end
	
	if InviteTable[Inviter] then
		
		print(Invitee.Name.." already has a pending party invite from "..Inviter.Name..".")
		
		return
		
	end
	
	if InvitesOnCooldown[Invitee][Inviter] then
		
		local Timestamp = workspace:GetServerTimeNow()
		
		if Timestamp < InvitesOnCooldown[Invitee][Inviter] then
			
			print(Inviter.Name.." cannot invite "..Invitee.Name.." for "..(InvitesOnCooldown[Invitee][Inviter] - Timestamp).."s.")
			
			return
				
		else
			
			InvitesOnCooldown[Invitee][Inviter] = nil
			
		end
		
	end
	
	local IsInviteeOccupied = false
	
	if PartyService.ActiveParties[Invitee] then
		
		IsInviteeOccupied = true
		
	else
		
		for _, Party in pairs(PartyService.ActiveParties) do

			for _, Member in pairs(Party) do
				
				if Member == Invitee then
					
					IsInviteeOccupied = true
					
				end
				
			end

		end
		
	end
	
	if IsInviteeOccupied == true then
		
		print(Invitee.Name.." is already in a party.")
		
		return
		
	end
	
	InviteTable[Inviter] = workspace:GetServerTimeNow()
	
	local Result = ReplicatedStorage.Remotes.InviteFunction:InvokeClient(Invitee, Inviter)
	
	if workspace:GetServerTimeNow() - Invites[Invitee][Inviter] >= 30 then
		
		print("Invite timed out.")
		
		return
		
	end
	
	InviteTable[Inviter] = nil
	
	if Result == true then
		
		local Party = PartyService.ActiveParties[Inviter]
		
		if not Party then
			
			Party = {}
			
			PartyService.ActiveParties[Inviter] = Party
			
			table.insert(PartyService.ActiveParties[Inviter], Invitee)
			
			ReplicatedStorage.Remotes.InviteEvent:FireClient(Inviter, "PartyEstablished", Invitee, true, Inviter, TableHelper.DeepCopy(PartyService.ActiveParties[Inviter]))
			
			ReplicatedStorage.Remotes.InviteEvent:FireClient(Invitee, "PartyEstablished", Invitee, false, Inviter, TableHelper.DeepCopy(PartyService.ActiveParties[Inviter]))
				
		else
			
			table.insert(Party, Invitee)
			
			ReplicatedStorage.Remotes.InviteEvent:FireClient(Inviter, "MemberAdded", Invitee, true, Inviter, TableHelper.DeepCopy(PartyService.ActiveParties[Inviter]))
			
			for _, Player: Player in pairs(Party) do
				
				ReplicatedStorage.Remotes.InviteEvent:FireClient(Player, "MemberAdded", Invitee, false, Inviter, TableHelper.DeepCopy(PartyService.ActiveParties[Inviter]))
				
			end
			
		end
		
		print(Inviter.Name.." has added "..Invitee.Name.." to their party. It now consists of "..tostring(#Party + 1).." people.")
		
		return
		
	else
		
		print(Invitee.Name.." has declined "..Inviter.Name.."'s invite.")
		
		return
		
	end
	
end

return PartyService
