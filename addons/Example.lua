--// ============================================================================
--// MONOBLOCK // OS - CUSTOM SCRIPT (Example.lua)
--// Replace YOUR_USER with your GitHub username!
--// ============================================================================

local repo = "https://raw.githubusercontent.com/xzshirooficiais-png/MonoBlockUI/main/"

local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

--// 1. Create the Main Window
local Window = Library:CreateWindow({
	Title = "MONOBLOCK // HUB",
	Footer = "CUSTOM v1.0",
	Serial = "0x9001",
	ToggleKeybind = Enum.KeyCode.M,
	AutoShow = true,
	BootSequence = true,
	Scanlines = true,
	NotifySide = "TopRight",
})

--// 2. Create Tabs
local Tabs = {
	Main     = Window:AddTab("Main", "Home"),
	Movement = Window:AddTab("Movement", "Modules"),
	Settings = Window:AddTab("Settings", "Settings"),
}

--// 3. Tab 1: Main (Demo Features & Buttons)
local LeftMain = Tabs.Main:AddLeftGroupbox("General Features", "Home", "[MAIN-1]")
local RightMain = Tabs.Main:AddRightGroupbox("Info & Actions", "Info", "[MAIN-2]")

local demoToggle = LeftMain:AddToggle("DemoFeature", {
	Text = "Demo Feature Toggle",
	Default = false,
	Tooltip = "Turns demo feature on or off",
	Callback = function(value)
		Library:Notify("FEATURE", "Demo Feature is now " .. (value and "ON" or "OFF"), 2.0)
	end
})

demoToggle:AddKeyPicker("DemoFeatureKey", {
	Default = "G",
	Mode = "Toggle",
	Text = "Demo Feature",
	SyncToggleState = true,
})

-- Extra controls that only appear when Demo Feature Toggle is ON
local DepBox = LeftMain:AddDependencyBox()
DepBox:AddSlider("DemoStrength", {
	Text = "Feature Intensity",
	Min = 1, Max = 100, Default = 50, Suffix = "%",
})
DepBox:AddDropdown("DemoMode", {
	Text = "Execution Mode",
	Values = { "FAST", "SAFE", "STEALTH" },
	Default = "SAFE",
})
DepBox:SetupDependencies({
	{ Library.Toggles.DemoFeature, true }
})

RightMain:AddLabel({ Text = "Edit Example.lua on GitHub to add your own tabs and features!", DoesWrap = true })
RightMain:AddDivider("ACTIONS")
RightMain:AddButton({
	Text = "SEND TOAST", Sfx = "Ping",
	Func = function()
		Library:Notify("HELLO", "Triggered from custom button!", 2.5)
	end
}):AddButton({
	Text = "PLAY PING", Sfx = "Ping",
	Func = function()
		Library:PlaySfx("Ping", 1.15, 1.0)
	end
})

--// 4. Tab 2: Movement (WalkSpeed, JumpPower & FOV)
local MoveLeft = Tabs.Movement:AddLeftGroupbox("Character Tuning", "Combat", "[MOV-1]")
local MoveRight = Tabs.Movement:AddRightGroupbox("Camera & Visuals", "Visuals", "[MOV-2]")

local function updateSpeed()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local enabled = Library.Toggles.SpeedToggle and Library.Toggles.SpeedToggle.Value
	local target = Library.Options.WalkSpeedSlider and Library.Options.WalkSpeedSlider.Value or 16
	hum.WalkSpeed = enabled and target or 16
end

MoveLeft:AddToggle("SpeedToggle", {
	Text = "Enable Speed Boost",
	Default = false,
	Callback = updateSpeed,
}):AddKeyPicker("SpeedKey", {
	Default = "F",
	Mode = "Toggle",
	Text = "Speed Boost",
	SyncToggleState = true,
})

MoveLeft:AddSlider("WalkSpeedSlider", {
	Text = "Walk Speed",
	Min = 16, Max = 80, Default = 32, Suffix = " WS",
	Callback = updateSpeed,
})

MoveLeft:AddSlider("JumpSlider", {
	Text = "Jump Power",
	Min = 50, Max = 150, Default = 50,
	Callback = function(v)
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.UseJumpPower = true
			hum.JumpPower = v
		end
	end
})

-- Re-apply speed on character respawn
Library:GiveSignal(LocalPlayer.CharacterAdded:Connect(function(char)
	char:WaitForChild("Humanoid", 5)
	task.wait(0.1)
	updateSpeed()
end))

-- Restore defaults if user clicks Unload UI
Library:OnUnload(function()
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 16
		hum.JumpPower = 50
	end
	if Workspace.CurrentCamera then
		Workspace.CurrentCamera.FieldOfView = 70
	end
end)

MoveRight:AddSlider("CameraFOV", {
	Text = "Field of View",
	Min = 50, Max = 110, Default = 70, Suffix = "°",
	Callback = function(v)
		if Workspace.CurrentCamera then
			Workspace.CurrentCamera.FieldOfView = v
		end
	end
})

--// 5. Tab 3: Settings (System + ThemeManager + SaveManager)
Window:AddMenuSettingsGroup(Tabs.Settings, "Left")

ThemeManager:SetLibrary(Library)
ThemeManager:SetFolder("MonoBlockOS")
ThemeManager:ApplyToTab(Tabs.Settings)

SaveManager:SetLibrary(Library)
SaveManager:SetFolder("MonoBlockOS")
SaveManager:IgnoreThemeSettings()
SaveManager:BuildConfigSection(Tabs.Settings)
SaveManager:LoadAutoloadConfig()
