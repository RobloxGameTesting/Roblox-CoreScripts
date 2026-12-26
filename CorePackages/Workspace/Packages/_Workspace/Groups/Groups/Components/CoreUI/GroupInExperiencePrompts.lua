local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local useState = React.useState

local PromptConnections = require(Package.Components.CoreUI.PromptConnections)
local GroupJoinPrompt = require(Package.Components.CoreUI.GroupJoinPrompt)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local Types = require(Package.Common.Types)

local _ = { PromptJoinGroup = "PromptJoinGroup" }

local byPromptType = { PromptJoinGroup = GroupJoinPrompt }

local function GroupInExperiencePrompts(p)
	local state, setState = useState({
		promptType = nil,
		promptData = nil,
		data = nil,
		callbacks = nil,
		promptQueue = {},
	})

	local promptData = state.promptData
	local promptType = state.promptType
	local data = state.data
	local callbacks = state.callbacks

	local closePrompt = React.useCallback(function()
		if Cryo.isEmpty(state.promptQueue) then
			setState({
				promptType = nil,
				promptData = nil,
				data = nil,
				callbacks = nil,
				promptQueue = {},
			})
		else
			setState(Cryo.Dictionary.join(state, {
				promptType = state.promptQueue[1].promptType,
				promptData = state.promptQueue[1].promptData,
				data = state.promptQueue[1].data,
				callbacks = state.promptQueue[1].callbacks,
				promptQueue = Cryo.List.removeIndex(state.promptQueue, 1),
			}))
		end
	end, { state, setState })

	local prompt
	if promptType then
		local entry = byPromptType[promptType]
		if entry then
			prompt = React.createElement(entry, {
				enableInputDelayed = p.enableInputDelayed,
				groupId = if promptData then promptData.groupId else nil,
				data = data,
				onJoin = if callbacks then callbacks.onJoin else nil,
				onClose = if callbacks then callbacks.onClose else nil,
			})
		else
			error(`Unexpected prompt type: {promptType}!`)
		end
	end

	local openGroupJoinPrompt = React.useCallback(
		function(groupId: number, data, callbacks)
			if state.promptType ~= nil then
				setState(Cryo.Dictionary.join(state, {
					promptQueue = Cryo.List.join(state.promptQueue, {
						{
							promptType = "PromptJoinGroup",
							promptData = { groupId = groupId },
							data = data,
							callbacks = callbacks,
						},
					}),
				}))
			else
				setState({
					promptType = "PromptJoinGroup",
					promptData = { groupId = groupId },
					data = data,
					callbacks = callbacks,
					promptQueue = {},
				})
			end
		end,
		{ state, setState }
	)

	return React.createElement(React.Fragment, {}, {
		PromptConnections = React.createElement(PromptConnections, {
			openGroupJoinPrompt = openGroupJoinPrompt,
			closePrompt = closePrompt,
		}),

		FocusNavigationCoreScriptsWrapper = if prompt
			then React.createElement(FocusRoot, {
				surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
				isIsolated = true,
				isAutoFocusRoot = true,
			}, { Prompt = prompt })
			else nil,
	})
end

return GroupInExperiencePrompts