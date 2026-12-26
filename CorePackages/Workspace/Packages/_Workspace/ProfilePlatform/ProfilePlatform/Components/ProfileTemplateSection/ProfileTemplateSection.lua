local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local CollectionLayoutStoreProvider = require(parent.CollectionViews).CollectionLayoutStoreProvider
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local Enums = require(ProfilePlatform.Common.Enums)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useDynamicSizeMargin = require(ProfilePlatform.Hooks.useDynamicSizeMargin)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local profileTemplateSections = require(script.Parent.profileTemplateSections)
local useSectionTemplate = require(script.Parent.useSectionTemplate)

local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint
local View = Foundation.View

local function ProfileTemplateSection(props)
	local profileTemplateSection = profileTemplateSections[props.section]
	local profileJsonComponent = useProfileJsonComponent(props.section)
	local inputData = React.useMemo(function()
		return profileTemplateSection.getInputData(profileJsonComponent)
	end, { profileTemplateSection, profileJsonComponent })
	local profileId = useProfileWrapperContext().profileId
	React.useEffect(function()
		if inputData and profileTemplateSection.loadData then
			profileTemplateSection.loadData(inputData, profileId)
		end
	end, { profileTemplateSection, inputData, profileId })
	local sectionTemplate, configKey = useSectionTemplate({
		section = props.section,
		robloxComponentType = profileTemplateSection.robloxComponentType,
		inputData = inputData,
	})

	local profileAnalyticsContext = useProfileAnalyticsContext()
	local dynamicSizeMargin, onAbsoluteSizeChanged = useDynamicSizeMargin()
	local container, setContainer = React.useState(nil)

	local additionalAnalyticsData = React.useMemo(function()
		return {
			collectionPosition = props.layoutOrder,
			profileSection = props.section,
		}
	end, { props.layoutOrder, props.section })

	local extraLocalProps = React.useMemo(function()
		return {
			scrollViewPositionChangedSignal = profileAnalyticsContext.scrollViewPositionChangedSignal,
		}
	end, { profileAnalyticsContext.scrollViewPositionChangedSignal })

	if not inputData or not sectionTemplate then
		return nil
	end

	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
		padding = { left = UDim.new(0, dynamicSizeMargin), right = UDim.new(0, dynamicSizeMargin) },
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, {
		Content = React.createElement(View, {
			tag = "size-full-0 auto-y",
			ref = setContainer,
		}, {
			CollectionLayoutStoreProvider = React.createElement(
				CollectionLayoutStoreProvider,
				{ container = container },
				{
					SduiFeatureEntryPoint = React.createElement(SduiFeatureEntryPoint, {
						appPage = AppPage.ProfilePlatform,
						configKey = configKey,
						shouldDisplayLoading = false,
						shouldDisplayError = false,
						additionalAnalyticsData = additionalAnalyticsData,
						extraLocalProps = extraLocalProps,
					}),
				}
			),
		}),
	})
end

return React.memo(ProfileTemplateSection)