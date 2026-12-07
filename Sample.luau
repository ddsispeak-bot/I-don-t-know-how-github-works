local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local DASH_TIME = 0.5
local DASH_SPEED = 100

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Connection: RBXScriptConnection?
local DiedConnection: RBXScriptConnection?
local Vel: LinearVelocity?
local Attachment: Attachment?
local SavedAutoRotate: boolean? = nil
local CurrentHumanoid: Humanoid?

local DashModule = {}

local function StopDash()
	if Connection then Connection:Disconnect() Connection = nil end
	if DiedConnection then DiedConnection:Disconnect() DiedConnection = nil end
	if Vel then Vel:Destroy() Vel = nil end
	if Attachment then Attachment:Destroy() Attachment = nil end
	if CurrentHumanoid and SavedAutoRotate ~= nil then
		CurrentHumanoid.AutoRotate = SavedAutoRotate
	end
	CurrentHumanoid, SavedAutoRotate = nil, nil
end

function DashModule.Dash()
	StopDash()

	local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
	local Root = Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local Humanoid = Character:FindFirstChildOfClass("Humanoid")
	if not Root or not Humanoid then return end

	CurrentHumanoid = Humanoid
	SavedAutoRotate = Humanoid.AutoRotate
	Humanoid.AutoRotate = false
	local RootCF = Root.CFrame
	local Vel = Vector3.zero

	Humanoid:ChangeState(Enum.HumanoidStateType.Freefall)

	Attachment = Instance.new("Attachment")
	Attachment.Parent = Root

	Vel = Instance.new("LinearVelocity")
	Vel.Attachment0 = Attachment
	Vel.RelativeTo = Enum.ActuatorRelativeTo.World
	Vel.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	Vel.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	Vel.MaxAxesForce = Vector3.new(1e5, 1e5, 1e5)
	Vel.VectorVelocity = Vector3.zero
	Vel.Parent = Root

	DiedConnection = Humanoid.Died:Once(StopDash)

	local Elapsed = 0
	local LockedDirection: Vector3? = nil
	
	local Look = Camera.CFrame.LookVector
	
	Vel.VectorVelocity = Look * DASH_SPEED

	Connection = RunService.Heartbeat:Connect(function(DT)
		Elapsed += DT
		if Elapsed >= DASH_TIME then
			StopDash()
			return
		end

		local CFramer = CFrame.new(Root.Position, Root.Position + Look)
		
		local Alpha = math.min((Elapsed / DASH_TIME) * 3, 1)
		Root.CFrame = Root.CFrame:Lerp(CFramer, Alpha)
	end)
end

DashModule.Stop = StopDash

return DashModule
