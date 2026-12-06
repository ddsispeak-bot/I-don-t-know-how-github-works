const JUMP_COOLDOWN = 1

local UserInputService = game:GetService("UserInputService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = game.Players.LocalPlayer

local Character = Player.Character or Player.CharacterAdded:Wait()

local Humanoid:Humanoid = Character:WaitForChild("Humanoid")

local CombatEvent = ReplicatedStorage.Remotes.CombatEvent

local CanDash = true

local CanJump = true

local JumpCooldownToken = 0

local JumpCounter = 0

local Keybinds = {

	["Light"] = "MouseButton1",

	["Block"] = "F",
	
	["Summon"] = "E",
 
	["Run"] = "LeftShift",

	["Ultimate"] = "G",

	["Skill1"] = "One",

	["Skill2"] = "Two",

	["Skill3"] = "Three",

	["Skill4"] = "Four"

}


Player.CharacterAdded:Connect(function(NewCharacter)

	Character = NewCharacter

	Humanoid = NewCharacter:FindFirstChild("Humanoid")

end)

local function GetInputEnum(Value)

	local Success, Result = pcall(function()

		return Enum.KeyCode[Value]

	end)

	if Success then

		return Result

	end

	Success, Result = pcall(function()

		return Enum.UserInputType[Value]

	end)

	if Success then

		return Result

	end

	return nil

end

UserInputService.InputBegan:Connect(function(Input, GameProcessedEvent)

	if GameProcessedEvent then return end

	for Index, Value in pairs(Keybinds) do

		local InputEnum = GetInputEnum(Value)

		if InputEnum and (InputEnum == Input.KeyCode or InputEnum == Input.UserInputType) then

			CombatEvent:FireServer(Index, true)

		end

	end

end)

UserInputService.InputEnded:Connect(function(Input, GameProcessedEvent)

	if GameProcessedEvent then return end

	for Index, Value in pairs(Keybinds) do

		local InputEnum = GetInputEnum(Value)

		if InputEnum and (InputEnum == Input.KeyCode or InputEnum == Input.UserInputType) then

			CombatEvent:FireServer(Index, false)

		end

	end

end)

Humanoid.StateChanged:Connect(function(_, NewState)

	if NewState == Enum.HumanoidStateType.Landed then

		JumpCounter = 0

		JumpCooldownToken += 1

		local CurrentToken = JumpCooldownToken

		task.delay(JUMP_COOLDOWN, function()

			if CurrentToken ~= JumpCooldownToken then return end

			Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)

			CanJump = true

		end)

	end

end)

local function OnJumpRequest()

	if Humanoid.FloorMaterial == Enum.Material.Air and JumpCounter < 1 and CanJump == true then

		CanJump = false

		JumpCounter += 1

		Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)

		Humanoid:Move(Vector3.new(0,50,0))

	end

end

UserInputService.JumpRequest:Connect(function()

	if CanJump == false then Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false) return end

	OnJumpRequest()

end)
