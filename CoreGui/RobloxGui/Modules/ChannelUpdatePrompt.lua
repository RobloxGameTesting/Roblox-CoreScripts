local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui.RobloxGui
local CorePackages = game:GetService("CorePackages")
local NotificationService = game:GetService("NotificationService")
local HttpService = game:GetService("HttpService")
local AppUpdateService = game:GetService("AppUpdateService")

local ErrorPrompt = require(RobloxGui.Modules.ErrorPrompt)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local function translateOrFallback(p, text, p2) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return RobloxTranslator:FormatByKey(p, p2)
	end)
	return success and result or text
end

local function performUpdate()
	AppUpdateService:PerformManagedUpdate()
end

local function resolveUpdateName(updateType, p) -- 1 equivalent call inferred from this helper
	if updateType == "BetaProgram" then
		return p.betaProgramName
	elseif updateType == "BoundChannel" then
		return p.channelName
	end
	return nil
end

local ChannelUpdatePrompt = {}

function ChannelUpdatePrompt.init()
	local options = {
		MessageTextScaled = true,
		HideErrorCode = true,
		MenuIsOpenKey = "ChannelUpdatePrompt",
	}
	local default = ErrorPrompt.new("Default", options)
	default:setParent(RobloxGui)

	local function showUpdatePrompt(kind: string, value: string?)
		local v = value or ""
		local result

		if kind == "BetaProgram" then
			result = translateOrFallback( -- inferred equivalent call
				"InGame.ChannelUpdatePrompt.Message.BetaProgram",
				'An update is required for the Beta Program you are in: "' .. v .. '".',
				{ RBX_NAME = v }
			)
		elseif kind == "BoundChannel" then
			result = translateOrFallback( -- inferred equivalent call
				"InGame.ChannelUpdatePrompt.Message.BoundChannel",
				'An update is required for the channel you are bound to: "' .. v .. '".',
				{ RBX_NAME = v }
			)
		else
			warn("ChannelUpdatePrompt: unknown updateType '" .. tostring(kind) .. "', skipping prompt")
			return
		end
		default:_open(result)
	end

	local list = {
		{
			Text = "Restart Now",
			LocalizationKey = "InGame.CommonUI.Button.RestartNow",
			LayoutOrder = 1,
			Callback = performUpdate,
			Primary = true,
		},
	}

	default:updateButtons(list)
	default:setErrorTitle("Update Required", "InGame.CommonUI.Title.UpdateRequired")

	local x = RobloxGui.AbsoluteSize.X
	local y = RobloxGui.AbsoluteSize.Y

	local function onScreenSizeChanged() -- 1 equivalent call inferred from this helper
		local x2 = RobloxGui.AbsoluteSize.X
		local y2 = RobloxGui.AbsoluteSize.Y
		if x ~= x2 or y ~= y2 then
			x = x2
			y = y2
			default:resizeWidthAndHeight(x, y)
		end
	end

	RobloxGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(onScreenSizeChanged)
	onScreenSizeChanged() -- inferred equivalent call

	NotificationService.RobloxEventReceived:Connect(function(p)
		if p.namespace == "ChannelUpdateRequired" then
			local decoded = HttpService:JSONDecode(p.detail)
			local updateName = resolveUpdateName(decoded.updateType, decoded) -- inferred equivalent call
			showUpdatePrompt(decoded.updateType, updateName)
		end
	end)

	local success, result = pcall(function()
		return AppUpdateService:GetProtocolLaunchUpdateType()
	end)
	local success2, result2 = pcall(function()
		return AppUpdateService:GetProtocolLaunchUpdateName()
	end)
	if success and result ~= "" then
		showUpdatePrompt(result, success2 and result2 or "")
	end
end

return ChannelUpdatePrompt