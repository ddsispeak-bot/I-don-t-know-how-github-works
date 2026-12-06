const ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cooldown = {}

local CooldownMT = {}

CooldownMT.__index = CooldownMT

local cooldowns = {}

--[[
	Register a new per-character cooldown
]]
function Cooldown.new(character: Model)
	
	local self = setmetatable({__newindex = function(tbl, key, value)
		
	end}, cooldowns)
	
	self.Character = character
	
	cooldowns[character] = self
	
	self:_init()
	
	return self
	
end

function CooldownMT:_init()
	
	self.Character.AncestryChanged:Connect(function(_, parent)
		
		if parent == nil then
			
			self:Destroy()
			
		end
		
	end)
	
end

function Cooldown:Destroy()
	
	if cooldowns[self.Character] then
		
		cooldowns[self.Character] = nil
		
	end

	setmetatable(self, nil)	
	
	table.clear(self)
	
end

--[[
	Checks if a move is on cooldown.
]]
function CooldownMT:Check(character: Model, moveName: string): boolean
	
	if not cooldowns[character][moveName] then
		
		return false
		
	end
	
	return true
	
end

function Cooldown:AddCooldown(character: Model, moveName: string, timestamp: number, duration: number)
	
	if not cooldowns[character] then
		
		return
			
	end
	
	if self:Check(character, moveName) then
		
		task.cancel(self[moveName]._CleanupTask)
		
		self[moveName] = nil
		
	end
	
	
	self[moveName] = {
		
		["Timestamp"] = timestamp,
		
		_CleanupTask = task.delay(duration, function()
			
			self[moveName] = nil
			
		end)
		
	}
	
end

return Cooldown
