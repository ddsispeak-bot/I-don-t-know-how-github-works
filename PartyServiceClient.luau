local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Players = game:GetService("Players")

local TableHelper = require(ReplicatedStorage.Modules.Shared.TableHelper)

local InviteFunction = ReplicatedStorage.Remotes.InviteFunction

local InviteEvent = ReplicatedStorage.Remotes.InviteEvent

local Player = game.Players.LocalPlayer

local Invites = Player.PlayerGui:WaitForChild("Main"):WaitForChild("Invites")

local Template = ReplicatedStorage.Assets.GUI.InviteTemplate

local Colors = {
	
	["Player 2"] = Color3.new(0, 0, 1),
	
	["Player 3"] = Color3.new(1, 1, 0),
	
	["Player 4"] = Color3.new(0, 1, 0)
	
}

LocalPlayerCurrentParty = {}

local function CreateGUI(Owner: Player, Members: any)
	
	assert(typeof(Members) == "table", "Son, this is not a table. :sob:")
	
	assert(#Members <= 3, "Son, your party has too many members. :tired:")
	
	local Player1Character = Owner.Character or Owner.CharacterAdded:Wait()
	
	local Player1Head = Player1Character:FindFirstChild("Head")
	
	local Player1GUI = Player1Head:FindFirstChild("PartyMemberGUI")
	
	if Player1GUI then
		
		print("Player 1 already has a GUI.")
		
	else
		
		local GUI = ReplicatedStorage.Assets.GUI.PartyMemberGUI:Clone()
		
		GUI.Parent = Player1Head
		
		GUI.Indicator.BackgroundColor3 = Color3.new(1, 0, 0)
		
	end
	
	for Index, Member: Player in pairs(Members) do
		
		local TrueIndex = Index + 1
		
		local MemberCharacter = Member.Character or Member.CharacterAdded:Wait()
		
		local MemberHead = MemberCharacter:FindFirstChild("Head")
		
		local MemberGUI = MemberHead:FindFirstChild("PartyMemberGUI")
		
		if MemberGUI then
			
			print("Player "..tostring(TrueIndex).." already has a GUI.")
			
		else
			
			local GUI = ReplicatedStorage.Assets.GUI.PartyMemberGUI:Clone()
			
			GUI.Parent = MemberHead
			
			GUI.Indicator.BackgroundColor3 = Colors["Player "..tostring(TrueIndex)]
			
		end
		
	end
	
end

InviteEvent.OnClientEvent:Connect(function(Request: string, MemberAdded: Player, LocalPlayerIsOwner: boolean, Owner: Player?, PartyTable: any?)
	
	if typeof(PartyTable) ~= "table" then
		
		print("Son, this is not a table. :sob:")
		
		return
		
	end
	
	if Request == "PartyEstablished" then
		
		if LocalPlayerIsOwner == true then
			
			LocalPlayerCurrentParty.Owner = Player
			
			LocalPlayerCurrentParty.Members = PartyTable
			
		else
			
			if not Owner or Owner == Player then return end
			
			LocalPlayerCurrentParty.Owner = Owner
			
			LocalPlayerCurrentParty.Members = PartyTable
			
		end
		
	elseif Request == "MemberAdded" then
		
		if LocalPlayerIsOwner == true then
			
			LocalPlayerCurrentParty.Owner = Player
			
			table.insert(LocalPlayerCurrentParty.Members, MemberAdded)
			
		else
			
			if not Owner or Owner == Player then return end
			
			LocalPlayerCurrentParty.Owner = Owner
			
			LocalPlayerCurrentParty.Members = PartyTable
			
		end
		
	end
	
	CreateGUI(Owner, PartyTable)
	
end)

InviteFunction.OnClientInvoke = function(Inviter: Player)
	
	local Reply = Instance.new("BindableEvent")
	
	local NewTemplate = Template:Clone()
	
	local Answered, Result = false, false
	
	local function Answer(Value: boolean)
		
		if Answered then return end
		
		Answered, Result = true, Value
		
		Reply:Fire()
		
	end
	
	NewTemplate.TextPrompt.Text = Inviter.Name.." is inviting you to their party. (30s)"
	
	NewTemplate.Accept.Activated:Connect(function() Answer(true) end)
	
	NewTemplate.Decline.Activated:Connect(function() Answer(false) end)
	
	NewTemplate.Parent = Invites
	
	local Value = 30
	
	task.spawn(function()
		
		for i = 1, 30 do

			Value -= 1

			task.wait(1)
			
			if NewTemplate then
				
				NewTemplate.TextPrompt.Text = Inviter.Name.." is inviting you to their party. ("..Value.."s)"
				
			end

		end
		
	end)
	
	if not Answered then Reply.Event:Wait() end
	
	NewTemplate:Destroy()
	
	Reply:Destroy()
	
	return Result
	
end

