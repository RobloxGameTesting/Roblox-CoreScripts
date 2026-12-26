local CoreGui = game:GetService("CoreGui")

local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local AccountUpgradeFlow = require(AccountUpgrade.AccountUpgradeFlow)

local byFlow = {
	[AccountUpgradeFlow.Pioneer] = {
		canDismiss = true,

		getView = function()
			return require(script.Parent.AccountUpgradePromptApp)
		end,
	},
}

local currentInExperienceAccountUpgradePrompt
local currentRoot

local InExperienceController = {}

local function isCurrentHost(a, b): boolean -- 2 equivalent calls inferred from this helper
	return currentRoot == a and currentInExperienceAccountUpgradePrompt == b
end

local function cleanupHost(root, inExperienceAccountUpgradePrompt)
	if not isCurrentHost(root, inExperienceAccountUpgradePrompt) then -- inferred equivalent call
		return
	end

	currentRoot = nil
	currentInExperienceAccountUpgradePrompt = nil
	if root then
		pcall(function()
			root:unmount()
		end)
	end
	if inExperienceAccountUpgradePrompt then
		inExperienceAccountUpgradePrompt:Destroy()
	end
end

function InExperienceController.unmount()
	cleanupHost(currentRoot, currentInExperienceAccountUpgradePrompt)
end

local function completeAfterCurrentEvent(root, inExperienceAccountUpgradePrompt, onComplete, p) -- 1 equivalent call inferred from this helper
	task.defer(function()
		if not isCurrentHost(root, inExperienceAccountUpgradePrompt) then -- inferred equivalent call
			return
		end

		cleanupHost(root, inExperienceAccountUpgradePrompt)
		if onComplete then
			onComplete(p)
		end
	end)
end

local function isMounted(): boolean -- 2 equivalent calls inferred from this helper
	return currentRoot ~= nil
		and currentInExperienceAccountUpgradePrompt ~= nil
		and currentInExperienceAccountUpgradePrompt.Parent == CoreGui
end

local function unmountStaleHost() -- 1 equivalent call inferred from this helper
	if currentRoot ~= nil and not isMounted() then -- inferred equivalent call
		InExperienceController.unmount()
	end
end

function InExperienceController.mount(p): string
	unmountStaleHost() -- inferred equivalent call
	if isMounted() then -- inferred equivalent call
		return "already_mounted"
	end

	local entry = byFlow[p.flow]
	if entry == nil then
		return "unsupported_flow"
	end

	local inExperienceAccountUpgradePrompt = Instance.new("ScreenGui")
	currentInExperienceAccountUpgradePrompt = inExperienceAccountUpgradePrompt
	local currentRoot2

	local success, result = pcall(function()
		inExperienceAccountUpgradePrompt.Name = "InExperienceAccountUpgradePrompt"
		inExperienceAccountUpgradePrompt.AutoLocalize = false
		inExperienceAccountUpgradePrompt.DisplayOrder = 6
		inExperienceAccountUpgradePrompt.IgnoreGuiInset = true
		inExperienceAccountUpgradePrompt.ResetOnSpawn = false
		inExperienceAccountUpgradePrompt.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		inExperienceAccountUpgradePrompt.Parent = CoreGui

		local root = ReactRoblox.createRoot(inExperienceAccountUpgradePrompt)
		currentRoot2 = root
		currentRoot = root
		local done = false
		local function fn(p2) -- 2 equivalent calls inferred from this helper
			if done then
				return
			end
			done = true
			completeAfterCurrentEvent(root, inExperienceAccountUpgradePrompt, p.onComplete, p2) -- inferred equivalent call
		end
		local function onComplete(result)
			fn({ -- inferred equivalent call
				reason = "success",
				result = result,
			})
		end

		local element

		if entry.canDismiss then
			local view = entry.getView()
			element = React.createElement(view, {
				flow = p.flow,
				onDismiss = function()
					fn({ reason = "user_closed" }) -- inferred equivalent call
				end,
				onComplete = onComplete,
			})
		else
			local view = entry.getView()
			element = React.createElement(view, {
				flow = p.flow,
				onComplete = onComplete,
			})
		end

		root:render(element)
	end)

	if not success then
		cleanupHost(currentRoot2, inExperienceAccountUpgradePrompt)
		error(result, 0)
	end

	return "mounted"
end

return InExperienceController