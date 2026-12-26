local splashScreenManager = script:FindFirstAncestor("SplashScreenManager")
local parent = splashScreenManager.Parent

local RunService = game:GetService("RunService")
local RunService2 = require(parent.MockableProxyServices).RunService

local splashScreenManagerFader
local function obfuscateEnvironment() -- 1 equivalent call inferred from this helper
	splashScreenManagerFader = Instance.new("ColorCorrectionEffect")
	if splashScreenManagerFader then
		splashScreenManagerFader.Name = "__SplashScreenManager_Fader__"
		splashScreenManagerFader.Parent = game:GetService("Lighting")

		splashScreenManagerFader.TintColor = Color3.new(0, 0, 0)
		splashScreenManagerFader.Enabled = true
	end
end

local function unobfuscateEnvironment() -- 1 equivalent call inferred from this helper
	if splashScreenManagerFader then
		splashScreenManagerFader:Destroy()
		splashScreenManagerFader = nil
	end
end

local flag = false
local isFPSAtTarget = true
local flag2 = false
local list = {}

local function callCallbacks() -- 2 equivalent calls inferred from this helper
	for _, item in list do
		item(isFPSAtTarget)
	end
end

local SplashScreenManager = {}

function SplashScreenManager.initialize(p: number, duration: number?, p2: number?)
	if not flag2 and not flag then
		isFPSAtTarget = false
		obfuscateEnvironment() -- inferred equivalent call
		callCallbacks() -- inferred equivalent call

		local list = {}
		local elapsed = 0
		local v = 1 / p
		local v2 = p2 or p

		local startTime = tick()
		local elapsed2 = 0

		local renderSteppedConnection
		local function fn() -- 1 equivalent call inferred from this helper
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end
			unobfuscateEnvironment() -- inferred equivalent call
			isFPSAtTarget = true
			flag2 = false
		end

		renderSteppedConnection = RunService2.RenderStepped:Connect(function(dt)
			elapsed2 = tick() - startTime

			table.insert(list, dt)
			elapsed += dt
			if #list > v2 then
				local v3 = table.remove(list, 1)
				if v3 ~= nil then
					elapsed -= v3
				end
			end

			local progress = elapsed / #list

			if
				duration and elapsed2 > duration
				or #list >= v2 and math.floor(progress * 100) <= math.floor(v * 100)
			then
				isFPSAtTarget = true
				callCallbacks() -- inferred equivalent call
				fn() -- inferred equivalent call
			end
		end)

		flag2 = true
	end
end

function SplashScreenManager.addStatusChangeListener(p)
	table.insert(list, p)
	return p
end

function SplashScreenManager.removeStatusChangeListener(value)
	for index, item in list do
		if item == value then
			table.remove(list, index)
		end
	end
end

function SplashScreenManager.isFPSAtTarget()
	return isFPSAtTarget
end

function SplashScreenManager.__setTestMode()
	flag = true
end

return SplashScreenManager