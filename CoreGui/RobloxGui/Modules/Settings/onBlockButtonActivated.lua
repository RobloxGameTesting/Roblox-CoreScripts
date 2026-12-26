local ContextActionService = game:GetService("ContextActionService")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Roact = require(CorePackages.Packages.Roact)
local Promise = require(CorePackages.Packages.Promise)

local CoreScriptsRootProvider = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon).CoreScriptsRootProvider

local BlockingAnalytics = require(script.Parent.Analytics.BlockingAnalytics)
local BlockingModalScreen = require(script.Parent.Components.Blocking.BlockingModalScreen)

local tree

local function fn() -- 2 equivalent calls inferred from this helper
	if tree ~= nil then
		Roact.unmount(tree)
		tree = nil
		ContextActionService:UnbindCoreAction("BlockingModalScreen")
	end
end

return function(player, p, source, p2)
	return Promise.new(function(resolve)
		local analytics = p or BlockingAnalytics.new()
		analytics:action("SettingsHub", "blockUserButtonClick", {
			blockeeUserId = player.UserId,
			source = source,
		})
		fn() -- inferred equivalent call

		local function closeModal()
			fn() -- inferred equivalent call
			resolve()
			if p2 and p2.onBlockingModalClose then
				p2.onBlockingModalClose()
			end
		end

		local blockingModalScreen = Roact.createElement(BlockingModalScreen, {
			player = player,
			closeModal = closeModal,
			analytics = analytics,
			source = source,
			onBlockingSuccess = p2 and p2.onBlockingSuccess or nil,
		})

		local element = Roact.createElement(CoreScriptsRootProvider, {}, {
			BlockingModalScreen = blockingModalScreen,
		})
		tree = Roact.mount(element, RobloxGui, "BlockingContainer")
		ContextActionService:BindCoreAction(
			"BlockingModalScreen",
			closeModal,
			false,
			Enum.KeyCode.ButtonB,
			Enum.KeyCode.Escape
		)
	end)
end