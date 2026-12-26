local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local React = require(parent.React)
local Promise = require(parent.Promise)
local EditDisplayName = require(script.Parent.EditDisplayName)

local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local UserProfiles = require(parent.UserProfiles)
local userProfileStore = UserProfiles.Stores.UserProfileStore.get()
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local updateUserDisplayName = require(EditProfile.Stores.Requests.updateUserDisplayName)
local validateUserDisplayName = require(EditProfile.Stores.Requests.validateUserDisplayName)
local AnalyticsServiceV2 = require(EditProfile.Analytics.AnalyticsServiceV2)

local FFlagEditProfileSkipUnchangedDisplayNameSave = require(EditProfile.Flags.FFlagEditProfileSkipUnchangedDisplayNameSave)

local function EditDisplayNameContainer(props)
	local localUserId = useLocalUserId()
	local namesByUserIds = React.useMemo(function()
		return userProfileStore.fetchNamesByUserIds({ tostring(localUserId) })
	end, { localUserId })
	local signalState = useSignalState(namesByUserIds)

	local initialDisplayName = React.useMemo(function()
		if signalState and signalState.status == "success" and signalState.data and #signalState.data > 0 then
			return signalState.data[1].names.getDisplayName(false) or ""
		end
		return ""
	end, { signalState })

	local state, setState = React.useState(initialDisplayName)
	local onDataChange = React.useCallback(function(p)
		setState(p)
	end, {})

	React.useEffect(function()
		AnalyticsServiceV2.sendDisplayNameModalLoaded()
	end, {})

	React.useEffect(
		function()
			props.registerSaveHandler(function()
				if FFlagEditProfileSkipUnchangedDisplayNameSave and state == initialDisplayName then
					return Promise.resolve()
				end
				return updateUserDisplayName(tostring(localUserId), state):andThen(function(displayName)
					AnalyticsServiceV2.sendDisplayNameSaved(state)
					if signalState and signalState.data and #signalState.data > 0 then
						local entry = signalState.data[1]
						if entry.names.setDisplayName then
							entry.names.setDisplayName(displayName)
						end
					end
				end)
			end)
		end,
		{
			props.registerSaveHandler,
			localUserId,
			state,
			signalState,
			if FFlagEditProfileSkipUnchangedDisplayNameSave then initialDisplayName else nil,
		}
	)

	local function validateDisplayName(p: string)
		return validateUserDisplayName(tostring(localUserId), p)
	end

	return React.createElement(EditDisplayName, {
		initialDisplayName = initialDisplayName,
		onDataChange = onDataChange,
		validateDisplayName = validateDisplayName,
		updateErrorState = props.updateErrorState,
		textBoxRef = props.textBoxRef,
	})
end

return EditDisplayNameContainer