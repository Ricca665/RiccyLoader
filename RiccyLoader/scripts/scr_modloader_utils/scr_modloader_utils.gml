#macro fa_none 0 // define constant that on old verison of GM didn't exist
#macro GM_is_sandboxed IS_SANDBOXXED
#macro _RICCYLOADER_OBJ_GMLIVE asset_get_index(RICCYLOADER_OBJ_GMLIVE_NAME)

enum mod_states{
	choosing = 0,
	running = 1,
}
enum mod_execution_events{
	init_event = -1,
	create_event = 0,
	step_event = 1,
	draw_event = 2,
	draw_gui_event = 3,
	cleanup_event = 4,
}

enum hook_registering_states{
	create_hook = 0,
	delete_hook = 1
}

enum runners{
	gmlive = 0,
	catspeak = 1,
}

globalvar IS_SANDBOXXED;

function mod_constructor(_version, _init = noone, _create=noone, _step=noone, _draw = noone, _draw_gui = noone, _cleanup=noone, _alarms = [], _name = "Unknown", _desc="Unknown", _author="Unknown", _mod_version="1.0.0", _internal=false, _runtime = "gmlive", _path_to_mod="") constructor{
	create = _create
	step = _step
	cleanup = _cleanup
	version = _version
	name = _name
	
	if _name == noone
		name = "Unknown"
		
	desc = _desc
	if _desc == noone
		desc = "Unknown"
	
	auth = _author
	if _author == noone
		auth = "Unknown"

	mod_version = _mod_version
	if _mod_version == noone
		mod_version = "1.0.0"

	draw = _draw
	draw_gui = _draw_gui
	internal = _internal
	sprites_to_free = []
	surfaces_to_free = []
	buffers_to_free = []
	audio_to_free = []
	ds_to_free = []
	init = _init
	alarms_functions = []
	array_copy(alarms_functions, 0, _alarms, 0, array_length(_alarms))
	alarms = array_create(array_length(alarms_functions), -1)
	
	global_array = [];
	
	runtime = _runtime
	enabled = false
	path_to_mod = _path_to_mod
}

#region utils
#region polyfills
var s = {"s":1}
try{
	struct_exists(s, "s");
}catch(e){
	function struct_exists(struct, name){
		return variable_struct_exists(struct, name)
	}
}

try{
	struct_get(s, "s");
}catch(e){
	function struct_get(struct, name){
		return variable_struct_get(struct, name)
	}
}
try{
	struct_remove(s, "s")
}catch(e){
	function struct_remove(struct, name){
		variable_struct_remove(struct, name)
	}
}
#region GM_is_sandboxxed
#macro IS_WINDOWS os_type == os_windows

if IS_WINDOWS{
	// pretty hacky check
	// so the reason why we check all files in system32 is because:
	// - Why would somebody go to the extent of erasing almost every single system file just for this check to fail?
	// - Most importantly *how*
	// So with that estabilished we check every single one, maybe some people don't have specific pngs, but almost all installs
	// are gonna have say cmd.exe, sethc.exe, plus a couple of important DLLs
	// but what if you could get rid of them? as cmd.exe isn't critical, nor sethc.exe, and i mean it takes maybe a second or
	// two, as the check runs only once at startup and still it's pretty cheap
	// anyway that aside gamemaker tells you "nah mate it ain't exist" if you disable the sandbox
	// as a sandboxxed runtime ONLY allows you to write & read from and to game storage (e.g. %appdata%/your_game_name)
	// if it instead tells you "yeah mate it exists" then it HAS to be disabled
	// again somebody could write a hook, and just tell it "yeah mate it exists" even if it doesn't
	// ......but geninuely, *why*, why would you?
	// now in theory it's possible to reroute the windows installation to another drive, but again *why* would you?????
	// what are you achieving???? it's going to fuck up everything anyway so!
	
	#region longass array
	var file_paths_to_check = [
		"C:/Windows/System32/0409",
		"C:/Windows/System32/07409496-a423-4a3e-b620-2cfb01a9318d_HyperV-ComputeNetwork.dll",
		"C:/Windows/System32/69fe178f-26e7-43a9-aa7d-2b616b672dde_eventlogservice.dll",
		"C:/Windows/System32/6bea57fb-8dfb-4177-9ae8-42e8b3529933_RuntimeDeviceInstall.dll",
		"C:/Windows/System32/@AdvancedKeySettingsNotification.png",
		"C:/Windows/System32/@AppHelpToast.png",
		"C:/Windows/System32/@AudioToastIcon.png",
		"C:/Windows/System32/@BackgroundAccessToastIcon.png",
		"C:/Windows/System32/@bitlockertoastimage.png",
		"C:/Windows/System32/@edptoastimage.png",
		"C:/Windows/System32/@EnrollmentToastIcon.png",
		"C:/Windows/System32/@language_notification_icon.png",
		"C:/Windows/System32/@optionalfeatures.png",
		"C:/Windows/System32/@StorageSenseToastIcon.png",
		"C:/Windows/System32/@VpnToastIcon.png",
		"C:/Windows/System32/@windows-hello-V4.1.gif",
		"C:/Windows/System32/@WindowsHelloFaceToastIcon.png",
		"C:/Windows/System32/@WindowsUpdateToastIcon.contrast-black.png",
		"C:/Windows/System32/@WindowsUpdateToastIcon.contrast-white.png",
		"C:/Windows/System32/@WindowsUpdateToastIcon.png",
		"C:/Windows/System32/@WirelessDisplayToast.png",
		"C:/Windows/System32/@WLOGO_48x48.png",
		"C:/Windows/System32/A-Volute",
		"C:/Windows/System32/aadauthhelper.dll",
		"C:/Windows/System32/aadcloudap.dll",
		"C:/Windows/System32/aadjcsp.dll",
		"C:/Windows/System32/aadtb.dll",
		"C:/Windows/System32/aadWamExtension.dll",
		"C:/Windows/System32/AarSvc.dll",
		"C:/Windows/System32/AboutSettingsHandlers.dll",
		"C:/Windows/System32/AboveLockAppHost.dll",
		"C:/Windows/System32/accessibilitycpl.dll",
		"C:/Windows/System32/accountaccessor.dll",
		"C:/Windows/System32/AccountsRt.dll",
		"C:/Windows/System32/AcGenral.dll",
		"C:/Windows/System32/AcLayers.dll",
		"C:/Windows/System32/acledit.dll",
		"C:/Windows/System32/aclui.dll",
		"C:/Windows/System32/acmigration.dll",
		"C:/Windows/System32/ACPBackgroundManagerPolicy.dll",
		"C:/Windows/System32/acppage.dll",
		"C:/Windows/System32/acproxy.dll",
		"C:/Windows/System32/AcSpecfc.dll",
		"C:/Windows/System32/ActionCenter.dll",
		"C:/Windows/System32/ActionCenterCPL.dll",
		"C:/Windows/System32/ActionQueue.dll",
		"C:/Windows/System32/ActivationClient.dll",
		"C:/Windows/System32/ActivationManager.dll",
		"C:/Windows/System32/ActivationVdev.dll",
		"C:/Windows/System32/activeds.dll",
		"C:/Windows/System32/activeds.tlb",
		"C:/Windows/System32/ActiveHours.png",
		"C:/Windows/System32/ActiveSyncCsp.dll",
		"C:/Windows/System32/ActiveSyncProvider.dll",
		"C:/Windows/System32/actxprxy.dll",
		"C:/Windows/System32/AcWinRT.dll",
		"C:/Windows/System32/AcXtrnal.dll",
		"C:/Windows/System32/AdaptiveCards.dll",
		"C:/Windows/System32/AddressParser.dll",
		"C:/Windows/System32/adhapi.dll",
		"C:/Windows/System32/adhsvc.dll",
		"C:/Windows/System32/AdmTmpl.dll",
		"C:/Windows/System32/adprop.dll",
		"C:/Windows/System32/adprovider.dll",
		"C:/Windows/System32/adrclient.dll",
		"C:/Windows/System32/adsiedit.dll",
		"C:/Windows/System32/adsiedit.msc",
		"C:/Windows/System32/adsldp.dll",
		"C:/Windows/System32/adsldpc.dll",
		"C:/Windows/System32/adsmsext.dll",
		"C:/Windows/System32/adsnt.dll",
		"C:/Windows/System32/adtschema.dll",
		"C:/Windows/System32/AdvancedEmojiDS.dll",
		"C:/Windows/System32/AdvancedInstallers",
		"C:/Windows/System32/advapi32.dll",
		"C:/Windows/System32/advapi32res.dll",
		"C:/Windows/System32/advpack.dll",
		"C:/Windows/System32/aeevts.dll",
		"C:/Windows/System32/aeinv.dll",
		"C:/Windows/System32/aemarebackup.dll",
		"C:/Windows/System32/aepic.dll",
		"C:/Windows/System32/agentactivationruntime.dll",
		"C:/Windows/System32/agentactivationruntimestarter.exe",
		"C:/Windows/System32/agentactivationruntimewindows.dll",
		"C:/Windows/System32/AgentService.exe",
		"C:/Windows/System32/AggregatorHost.exe",
		"C:/Windows/System32/aitstatic.exe",
		"C:/Windows/System32/AJRouter.dll",
		"C:/Windows/System32/alg.exe",
		"C:/Windows/System32/altspace.dll",
		"C:/Windows/System32/am-et",
		"C:/Windows/System32/amcompat.tlb",
		"C:/Windows/System32/amsi.dll",
		"C:/Windows/System32/amsiproxy.dll",
		"C:/Windows/System32/amstream.dll",
		"C:/Windows/System32/AnalogCommonProxyStub.dll",
		"C:/Windows/System32/apds.dll",
		"C:/Windows/System32/APHostClient.dll",
		"C:/Windows/System32/APHostRes.dll",
		"C:/Windows/System32/APHostService.dll",
		"C:/Windows/System32/apisampling.dll",
		"C:/Windows/System32/ApiSetHost.AppExecutionAlias.dll",
		"C:/Windows/System32/apisetschema.dll",
		"C:/Windows/System32/APMon.dll",
		"C:/Windows/System32/APMonUI.dll",
		"C:/Windows/System32/AppContracts.dll",
		"C:/Windows/System32/AppExtension.dll",
		"C:/Windows/System32/apphelp.dll",
		"C:/Windows/System32/Apphlpdm.dll",
		"C:/Windows/System32/AppHostRegistrationVerifier.exe",
		"C:/Windows/System32/appidapi.dll",
		"C:/Windows/System32/appidcertstorecheck.exe",
		"C:/Windows/System32/appidpolicyconverter.exe",
		"C:/Windows/System32/AppIdPolicyEngineApi.dll",
		"C:/Windows/System32/appidsvc.dll",
		"C:/Windows/System32/appidtel.exe",
		"C:/Windows/System32/appinfo.dll",
		"C:/Windows/System32/appinfoext.dll",
		"C:/Windows/System32/AppInstallerPrompt.Desktop.dll",
		"C:/Windows/System32/ApplicationControlCSP.dll",
		"C:/Windows/System32/ApplicationFrame.dll",
		"C:/Windows/System32/ApplicationFrameHost.exe",
		"C:/Windows/System32/AppListBackupLauncher.dll",
		"C:/Windows/System32/AppLocker",
		"C:/Windows/System32/AppLockerCSP.dll",
		"C:/Windows/System32/ApplySettingsTemplateCatalog.exe",
		"C:/Windows/System32/ApplyTrustOffline.exe",
		"C:/Windows/System32/AppManagementConfiguration.dll",
		"C:/Windows/System32/appmgmts.dll",
		"C:/Windows/System32/appmgr.dll",
		"C:/Windows/System32/AppMon.dll",
		"C:/Windows/System32/AppointmentActivation.dll",
		"C:/Windows/System32/AppointmentApis.dll",
		"C:/Windows/System32/appraiser",
		"C:/Windows/System32/appraiser.dll",
		"C:/Windows/System32/AppReadiness.dll",
		"C:/Windows/System32/apprepapi.dll",
		"C:/Windows/System32/AppResolver.dll",
		"C:/Windows/System32/ApproveChildRequest.exe",
		"C:/Windows/System32/appsruprov.dll",
		"C:/Windows/System32/AppV",
		"C:/Windows/System32/AppVCatalog.dll",
		"C:/Windows/System32/AppVClient.exe",
		"C:/Windows/System32/AppvClientEventLog.dll",
		"C:/Windows/System32/AppVClientPS.dll",
		"C:/Windows/System32/AppVDllSurrogate.exe",
		"C:/Windows/System32/AppVEntStreamingManager.dll",
		"C:/Windows/System32/AppVEntSubsystemController.dll",
		"C:/Windows/System32/AppVEntSubsystems64.dll",
		"C:/Windows/System32/AppVEntVirtualization.dll",
		"C:/Windows/System32/appverif.exe",
		"C:/Windows/System32/appverifUI.dll",
		"C:/Windows/System32/appvetwclientres.dll",
		"C:/Windows/System32/appvetwsharedperformance.dll",
		"C:/Windows/System32/appvetwstreamingux.dll",
		"C:/Windows/System32/AppVFileSystemMetadata.dll",
		"C:/Windows/System32/AppVIntegration.dll",
		"C:/Windows/System32/AppVManifest.dll",
		"C:/Windows/System32/AppVNice.exe",
		"C:/Windows/System32/AppVOrchestration.dll",
		"C:/Windows/System32/AppVPolicy.dll",
		"C:/Windows/System32/AppVPublishing.dll",
		"C:/Windows/System32/AppVReporting.dll",
		"C:/Windows/System32/AppVScripting.dll",
		"C:/Windows/System32/AppVSentinel.dll",
		"C:/Windows/System32/AppVShNotify.exe",
		"C:/Windows/System32/AppVStreamingUX.dll",
		"C:/Windows/System32/AppVStreamMap.dll",
		"C:/Windows/System32/AppVTerminator.dll",
		"C:/Windows/System32/appwiz.cpl",
		"C:/Windows/System32/AppxAllUserStore.dll",
		"C:/Windows/System32/AppXApplicabilityBlob.dll",
		"C:/Windows/System32/AppxApplicabilityEngine.dll",
		"C:/Windows/System32/AppXDeploymentClient.dll",
		"C:/Windows/System32/AppXDeploymentExtensions.desktop.dll",
		"C:/Windows/System32/AppXDeploymentExtensions.onecore.dll",
		"C:/Windows/System32/AppXDeploymentServer.dll",
		"C:/Windows/System32/AppxPackaging.dll",
		"C:/Windows/System32/AppxProvisioning.xml",
		"C:/Windows/System32/AppxSip.dll",
		"C:/Windows/System32/AppxStreamingDataSourcePS.dll",
		"C:/Windows/System32/AppxSysprep.dll",
		"C:/Windows/System32/ar-SA",
		"C:/Windows/System32/archiveint.dll",
		"C:/Windows/System32/ARP.EXE",
		"C:/Windows/System32/asferror.dll",
		"C:/Windows/System32/aspnet_counters.dll",
		"C:/Windows/System32/AssignedAccessCsp.dll",
		"C:/Windows/System32/AssignedAccessGuard.exe",
		"C:/Windows/System32/AssignedAccessManager.dll",
		"C:/Windows/System32/assignedaccessmanagersvc.dll",
		"C:/Windows/System32/assignedaccessproviderevents.dll",
		"C:/Windows/System32/AssignedAccessRuntime.dll",
		"C:/Windows/System32/AssignedAccessShellProxy.dll",
		"C:/Windows/System32/asycfilt.dll",
		"C:/Windows/System32/at.exe",
		"C:/Windows/System32/AtBroker.exe",
		"C:/Windows/System32/atl.dll",
		"C:/Windows/System32/atl100.dll",
		"C:/Windows/System32/atl110.dll",
		"C:/Windows/System32/atlthunk.dll",
		"C:/Windows/System32/atmlib.dll",
		"C:/Windows/System32/attrib.exe",
		"C:/Windows/System32/audiodg.exe",
		"C:/Windows/System32/AudioEndpointBuilder.dll",
		"C:/Windows/System32/AudioEng.dll",
		"C:/Windows/System32/AudioHandlers.dll",
		"C:/Windows/System32/AUDIOKSE.dll",
		"C:/Windows/System32/audioresourceregistrar.dll",
		"C:/Windows/System32/AudioSes.dll",
		"C:/Windows/System32/audiosrv.dll",
		"C:/Windows/System32/AudioSrvPolicyManager.dll",
		"C:/Windows/System32/auditcse.dll",
		"C:/Windows/System32/AuditNativeSnapIn.dll",
		"C:/Windows/System32/auditpol.exe",
		"C:/Windows/System32/auditpolcore.dll",
		"C:/Windows/System32/AuditPolicyGPInterop.dll",
		"C:/Windows/System32/auditpolmsg.dll",
		"C:/Windows/System32/AuthBroker.dll",
		"C:/Windows/System32/AuthBrokerUI.dll",
		"C:/Windows/System32/authentication.dll",
		"C:/Windows/System32/AuthExt.dll",
		"C:/Windows/System32/authfwcfg.dll",
		"C:/Windows/System32/AuthFWGP.dll",
		"C:/Windows/System32/AuthFWSnapin.dll",
		"C:/Windows/System32/AuthFWWizFwk.dll",
		"C:/Windows/System32/AuthHost.exe",
		"C:/Windows/System32/AuthHostProxy.dll",
		"C:/Windows/System32/authui.dll",
		"C:/Windows/System32/authz.dll",
		"C:/Windows/System32/autochk.exe",
		"C:/Windows/System32/autoconv.exe",
		"C:/Windows/System32/autofmt.exe",
		"C:/Windows/System32/AutomaticAppSignInPolicy.dll",
		"C:/Windows/System32/autopilot.dll",
		"C:/Windows/System32/autopilotdiag.dll",
		"C:/Windows/System32/autoplay.dll",
		"C:/Windows/System32/autotimesvc.dll",
		"C:/Windows/System32/AverageRoom.bin",
		"C:/Windows/System32/avicap32.dll",
		"C:/Windows/System32/avifil32.dll",
		"C:/Windows/System32/avrt.dll",
		"C:/Windows/System32/AxInstSv.dll",
		"C:/Windows/System32/AxInstUI.exe",
		"C:/Windows/System32/azman.msc",
		"C:/Windows/System32/azroles.dll",
		"C:/Windows/System32/azroleui.dll",
		"C:/Windows/System32/AzSqlExt.dll",
		"C:/Windows/System32/AzureCheck-events.dll",
		"C:/Windows/System32/AzureSettingSyncProvider.dll",
		"C:/Windows/System32/baaupdate.exe",
		"C:/Windows/System32/BackgroundMediaPolicy.dll",
		"C:/Windows/System32/backgroundTaskHost.exe",
		"C:/Windows/System32/BackgroundTransferHost.exe",
		"C:/Windows/System32/BamSettingsClient.dll",
		"C:/Windows/System32/BarcodeProvisioningPlugin.dll",
		"C:/Windows/System32/basecsp.dll",
		"C:/Windows/System32/basesrv.dll",
		"C:/Windows/System32/bash.exe",
		"C:/Windows/System32/batmeter.dll",
		"C:/Windows/System32/bcastdvr.proxy.dll",
		"C:/Windows/System32/BcastDVRBroker.dll",
		"C:/Windows/System32/BcastDVRClient.dll",
		"C:/Windows/System32/BcastDVRCommon.dll",
		"C:/Windows/System32/bcastdvruserservice.dll",
		"C:/Windows/System32/bcd.dll",
		"C:/Windows/System32/bcdboot.exe",
		"C:/Windows/System32/bcdedit.exe",
		"C:/Windows/System32/bcdprov.dll",
		"C:/Windows/System32/bcdsrv.dll",
		"C:/Windows/System32/BCP47Langs.dll",
		"C:/Windows/System32/BCP47mrm.dll",
		"C:/Windows/System32/bcrypt.dll",
		"C:/Windows/System32/bcryptprimitives.dll",
		"C:/Windows/System32/bdaplgin.ax",
		"C:/Windows/System32/bdechangepin.exe",
		"C:/Windows/System32/BdeHdCfg.exe",
		"C:/Windows/System32/BdeHdCfgLib.dll",
		"C:/Windows/System32/bderepair.dll",
		"C:/Windows/System32/bdesvc.dll",
		"C:/Windows/System32/BdeSysprep.dll",
		"C:/Windows/System32/bdeui.dll",
		"C:/Windows/System32/BdeUISrv.exe",
		"C:/Windows/System32/bdeunlock.exe",
		"C:/Windows/System32/BestPractices",
		"C:/Windows/System32/BFE.DLL",
		"C:/Windows/System32/bg-BG",
		"C:/Windows/System32/bi.dll",
		"C:/Windows/System32/bidispl.dll",
		"C:/Windows/System32/bindfltapi.dll",
		"C:/Windows/System32/BingASDS.dll",
		"C:/Windows/System32/BingFilterDS.dll",
		"C:/Windows/System32/BingMaps.dll",
		"C:/Windows/System32/BingOnlineServices.dll",
		"C:/Windows/System32/BioCredProv.dll",
		"C:/Windows/System32/BioIso.exe",
		"C:/Windows/System32/bisrv.dll",
		"C:/Windows/System32/BitLockerCsp.dll",
		"C:/Windows/System32/BitLockerDeviceEncryption.exe",
		"C:/Windows/System32/BitLockerWizard.exe",
		"C:/Windows/System32/BitLockerWizardElev.exe",
		"C:/Windows/System32/bitsadmin.exe",
		"C:/Windows/System32/bitsigd.dll",
		"C:/Windows/System32/bitsperf.dll",
		"C:/Windows/System32/BitsProxy.dll",
		"C:/Windows/System32/biwinrt.dll",
		"C:/Windows/System32/BlbEvents.dll",
		"C:/Windows/System32/blbres.dll",
		"C:/Windows/System32/blb_ps.dll",
		"C:/Windows/System32/BluetoothApis.dll",
		"C:/Windows/System32/BluetoothDesktopHandlers.dll",
		"C:/Windows/System32/BluetoothPairingSystemToastIcon.contrast-black.png",
		"C:/Windows/System32/BluetoothPairingSystemToastIcon.contrast-high.png",
		"C:/Windows/System32/BluetoothPairingSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/BluetoothPairingSystemToastIcon.png",
		"C:/Windows/System32/BluetoothSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/BluetoothSystemToastIcon.png",
		"C:/Windows/System32/bnmanager.dll",
		"C:/Windows/System32/Boot",
		"C:/Windows/System32/boot.sdi",
		"C:/Windows/System32/bootcfg.exe",
		"C:/Windows/System32/bootim.exe",
		"C:/Windows/System32/BootMenuUX.dll",
		"C:/Windows/System32/bootsect.exe",
		"C:/Windows/System32/bootstr.dll",
		"C:/Windows/System32/bootux.dll",
		"C:/Windows/System32/BOOTVID.DLL",
		"C:/Windows/System32/bopomofo.uce",
		"C:/Windows/System32/BPAInst.dll",
		"C:/Windows/System32/bridgeres.dll",
		"C:/Windows/System32/bridgeunattend.exe",
		"C:/Windows/System32/BrokerLib.dll",
		"C:/Windows/System32/browcli.dll",
		"C:/Windows/System32/browserbroker.dll",
		"C:/Windows/System32/browserexport.exe",
		"C:/Windows/System32/BrowserSettingSync.dll",
		"C:/Windows/System32/browser_broker.exe",
		"C:/Windows/System32/browseui.dll",
		"C:/Windows/System32/BTAGService.dll",
		"C:/Windows/System32/BthAvctpSvc.dll",
		"C:/Windows/System32/BthAvrcp.dll",
		"C:/Windows/System32/BthAvrcpAppSvc.dll",
		"C:/Windows/System32/bthci.dll",
		"C:/Windows/System32/BthMtpContextHandler.dll",
		"C:/Windows/System32/bthpanapi.dll",
		"C:/Windows/System32/BthpanContextHandler.dll",
		"C:/Windows/System32/Bthprops",
		"C:/Windows/System32/bthprops.cpl",
		"C:/Windows/System32/BthRadioMedia.dll",
		"C:/Windows/System32/bthserv.dll",
		"C:/Windows/System32/BthTelemetry.dll",
		"C:/Windows/System32/bthudtask.exe",
		"C:/Windows/System32/btpanui.dll",
		"C:/Windows/System32/Bubbles.scr",
		"C:/Windows/System32/BWContextHandler.dll",
		"C:/Windows/System32/ByteCodeGenerator.exe",
		"C:/Windows/System32/c28c7a4e-a619-4463-82b7-0fc9cc7187f5_HyperV-ComputeStorage.dll",
		"C:/Windows/System32/c4d66f00-b6f0-4439-ac9b-c5ea13fe54d7_HyperV-ComputeCore.dll",
		"C:/Windows/System32/cabapi.dll",
		"C:/Windows/System32/cabinet.dll",
		"C:/Windows/System32/cabview.dll",
		"C:/Windows/System32/cacls.exe",
		"C:/Windows/System32/calc.exe",
		"C:/Windows/System32/CallButtons.dll",
		"C:/Windows/System32/CallButtons.ProxyStub.dll",
		"C:/Windows/System32/CallHistoryClient.dll",
		"C:/Windows/System32/CameraCaptureUI.dll",
		"C:/Windows/System32/CameraSettingsUIHost.exe",
		"C:/Windows/System32/CapabilityAccessHandlers.dll",
		"C:/Windows/System32/CapabilityAccessManager.dll",
		"C:/Windows/System32/CapabilityAccessManagerClient.dll",
		"C:/Windows/System32/capauthz.dll",
		"C:/Windows/System32/capiprovider.dll",
		"C:/Windows/System32/capisp.dll",
		"C:/Windows/System32/CaptureService.dll",
		"C:/Windows/System32/CastingShellExt.dll",
		"C:/Windows/System32/CastLaunch.dll",
		"C:/Windows/System32/CastSrv.exe",
		"C:/Windows/System32/CatRoot",
		"C:/Windows/System32/catroot2",
		"C:/Windows/System32/catsrv.dll",
		"C:/Windows/System32/catsrvps.dll",
		"C:/Windows/System32/catsrvut.dll",
		"C:/Windows/System32/CBDHSvc.dll",
		"C:/Windows/System32/cca.dll",
		"C:/Windows/System32/cdd.dll",
		"C:/Windows/System32/cdosys.dll",
		"C:/Windows/System32/cdp.dll",
		"C:/Windows/System32/cdprt.dll",
		"C:/Windows/System32/cdpsvc.dll",
		"C:/Windows/System32/cdpusersvc.dll",
		"C:/Windows/System32/CellularAPI.dll",
		"C:/Windows/System32/cellulardatacapabilityhandler.dll",
		"C:/Windows/System32/cemapi.dll",
		"C:/Windows/System32/cero.rs",
		"C:/Windows/System32/certca.dll",
		"C:/Windows/System32/certcli.dll",
		"C:/Windows/System32/certCredProvider.dll",
		"C:/Windows/System32/certenc.dll",
		"C:/Windows/System32/CertEnroll.dll",
		"C:/Windows/System32/CertEnrollCtrl.exe",
		"C:/Windows/System32/CertEnrollUI.dll",
		"C:/Windows/System32/certlm.msc",
		"C:/Windows/System32/certmgr.dll",
		"C:/Windows/System32/certmgr.msc",
		"C:/Windows/System32/CertPKICmdlet.dll",
		"C:/Windows/System32/CertPolEng.dll",
		"C:/Windows/System32/certprop.dll",
		"C:/Windows/System32/certreq.exe",
		"C:/Windows/System32/certutil.exe",
		"C:/Windows/System32/cewmdm.dll",
		"C:/Windows/System32/CExecSvc.exe",
		"C:/Windows/System32/cfgbkend.dll",
		"C:/Windows/System32/cfgmgr32.dll",
		"C:/Windows/System32/CfgSPCellular.dll",
		"C:/Windows/System32/CfgSPPolicy.dll",
		"C:/Windows/System32/cflapi.dll",
		"C:/Windows/System32/cfmifs.dll",
		"C:/Windows/System32/cfmifsproxy.dll",
		"C:/Windows/System32/Chakra.dll",
		"C:/Windows/System32/Chakradiag.dll",
		"C:/Windows/System32/Chakrathunk.dll",
		"C:/Windows/System32/change.exe",
		"C:/Windows/System32/changepk.exe",
		"C:/Windows/System32/charmap.exe",
		"C:/Windows/System32/chartv.dll",
		"C:/Windows/System32/ChatApis.dll",
		"C:/Windows/System32/chcp.com",
		"C:/Windows/System32/CheckNetIsolation.exe",
		"C:/Windows/System32/chglogon.exe",
		"C:/Windows/System32/chgport.exe",
		"C:/Windows/System32/chgusr.exe",
		"C:/Windows/System32/chkdsk.exe",
		"C:/Windows/System32/chkntfs.exe",
		"C:/Windows/System32/chkwudrv.dll",
		"C:/Windows/System32/choice.exe",
		"C:/Windows/System32/ChsStrokeDS.dll",
		"C:/Windows/System32/chs_singlechar_pinyin.dat",
		"C:/Windows/System32/ChtAdvancedDS.dll",
		"C:/Windows/System32/ChtBopomofoDS.dll",
		"C:/Windows/System32/ChtCangjieDS.dll",
		"C:/Windows/System32/ChtHkStrokeDS.dll",
		"C:/Windows/System32/ChtQuickDS.dll",
		"C:/Windows/System32/ChxAPDS.dll",
		"C:/Windows/System32/ChxDecoder.dll",
		"C:/Windows/System32/ChxHAPDS.dll",
		"C:/Windows/System32/chxinputrouter.dll",
		"C:/Windows/System32/chxranker.dll",
		"C:/Windows/System32/CHxReadingStringIME.dll",
		"C:/Windows/System32/ci.dll",
		"C:/Windows/System32/cic.dll",
		"C:/Windows/System32/CIDiag.exe",
		"C:/Windows/System32/cimfs.dll",
		"C:/Windows/System32/cipher.exe",
		"C:/Windows/System32/CIRCoInst.dll",
		"C:/Windows/System32/CIWmi.dll",
		"C:/Windows/System32/clb.dll",
		"C:/Windows/System32/clbcatq.dll",
		"C:/Windows/System32/cldapi.dll",
		"C:/Windows/System32/cleanmgr.exe",
		"C:/Windows/System32/CleanPCCSP.dll",
		"C:/Windows/System32/clfsw32.dll",
		"C:/Windows/System32/cliconfg.dll",
		"C:/Windows/System32/cliconfg.exe",
		"C:/Windows/System32/cliconfg.rll",
		"C:/Windows/System32/clip.exe",
		"C:/Windows/System32/ClipboardServer.dll",
		"C:/Windows/System32/Clipc.dll",
		"C:/Windows/System32/ClipSVC.dll",
		"C:/Windows/System32/ClipUp.exe",
		"C:/Windows/System32/clipwinrt.dll",
		"C:/Windows/System32/cloudAP.dll",
		"C:/Windows/System32/CloudDomainJoinAUG.dll",
		"C:/Windows/System32/CloudDomainJoinDataModelServer.dll",
		"C:/Windows/System32/CloudExperienceHost.dll",
		"C:/Windows/System32/CloudExperienceHostBroker.dll",
		"C:/Windows/System32/CloudExperienceHostBroker.exe",
		"C:/Windows/System32/CloudExperienceHostCommon.dll",
		"C:/Windows/System32/CloudExperienceHostRedirection.dll",
		"C:/Windows/System32/CloudExperienceHostUser.dll",
		"C:/Windows/System32/cloudidsvc.dll",
		"C:/Windows/System32/CloudIdWxhExtension.dll",
		"C:/Windows/System32/CloudNotifications.exe",
		"C:/Windows/System32/CloudRestoreLauncher.dll",
		"C:/Windows/System32/clrhost.dll",
		"C:/Windows/System32/clusapi.dll",
		"C:/Windows/System32/cmcfg32.dll",
		"C:/Windows/System32/cmclient.dll",
		"C:/Windows/System32/cmd.exe",
		"C:/Windows/System32/cmdext.dll",
		"C:/Windows/System32/cmdiag.exe",
		"C:/Windows/System32/cmdial32.dll",
		"C:/Windows/System32/cmdkey.exe",
		"C:/Windows/System32/cmdl32.exe",
		"C:/Windows/System32/cmgrcspps.dll",
		"C:/Windows/System32/cmifw.dll",
		"C:/Windows/System32/cmimageworker.exe",
		"C:/Windows/System32/cmintegrator.dll",
		"C:/Windows/System32/cmlua.dll",
		"C:/Windows/System32/cmmon32.exe",
		"C:/Windows/System32/cmpbk32.dll",
		"C:/Windows/System32/cmproxyd.exe",
		"C:/Windows/System32/CmService.dll",
		"C:/Windows/System32/cmstp.exe",
		"C:/Windows/System32/cmstplua.dll",
		"C:/Windows/System32/cmutil.dll",
		"C:/Windows/System32/cngcredui.dll",
		"C:/Windows/System32/cngprovider.dll",
		"C:/Windows/System32/cnvfat.dll",
		"C:/Windows/System32/cob-au.rs",
		"C:/Windows/System32/CodeIntegrity",
		"C:/Windows/System32/CodeIntegrityAggregator.dll",
		"C:/Windows/System32/cofire.exe",
		"C:/Windows/System32/cofiredm.dll",
		"C:/Windows/System32/colbact.dll",
		"C:/Windows/System32/coloradapterclient.dll",
		"C:/Windows/System32/COLORCNV.DLL",
		"C:/Windows/System32/colorcpl.exe",
		"C:/Windows/System32/colorui.dll",
		"C:/Windows/System32/Com",
		"C:/Windows/System32/combase.dll",
		"C:/Windows/System32/comcat.dll",
		"C:/Windows/System32/comctl32.dll",
		"C:/Windows/System32/comdlg32.dll",
		"C:/Windows/System32/comexp.msc",
		"C:/Windows/System32/coml2.dll",
		"C:/Windows/System32/comp.exe",
		"C:/Windows/System32/compact.exe",
		"C:/Windows/System32/compatrel",
		"C:/Windows/System32/CompatTelRunner.exe",
		"C:/Windows/System32/compmgmt.msc",
		"C:/Windows/System32/CompMgmtLauncher.exe",
		"C:/Windows/System32/ComposableShellProxyStub.dll",
		"C:/Windows/System32/ComposerFramework.dll",
		"C:/Windows/System32/CompPkgSrv.exe",
		"C:/Windows/System32/CompPkgSup.dll",
		"C:/Windows/System32/compstui.dll",
		"C:/Windows/System32/computecore.dll",
		"C:/Windows/System32/computelibeventlog.dll",
		"C:/Windows/System32/computenetwork.dll",
		"C:/Windows/System32/ComputerDefaults.exe",
		"C:/Windows/System32/ComputerToastIcon.contrast-white.png",
		"C:/Windows/System32/ComputerToastIcon.png",
		"C:/Windows/System32/computestorage.dll",
		"C:/Windows/System32/comrepl.dll",
		"C:/Windows/System32/comres.dll",
		"C:/Windows/System32/comsnap.dll",
		"C:/Windows/System32/comsvcs.dll",
		"C:/Windows/System32/comuid.dll",
		"C:/Windows/System32/concrt140.dll",
		"C:/Windows/System32/concrt140d.dll",
		"C:/Windows/System32/config",
		"C:/Windows/System32/configmanager2.dll",
		"C:/Windows/System32/Configuration",
		"C:/Windows/System32/ConfigureExpandedStorage.dll",
		"C:/Windows/System32/conhost.exe",
		"C:/Windows/System32/ConhostV1.dll",
		"C:/Windows/System32/connect.dll",
		"C:/Windows/System32/ConnectedAccountState.dll",
		"C:/Windows/System32/consent.exe",
		"C:/Windows/System32/ConsentExperienceCommon.dll",
		"C:/Windows/System32/ConsentUX.dll",
		"C:/Windows/System32/ConsentUxClient.dll",
		"C:/Windows/System32/console.dll",
		"C:/Windows/System32/ConsoleLogon.dll",
		"C:/Windows/System32/ConstraintIndex.Search.dll",
		"C:/Windows/System32/ContactActivation.dll",
		"C:/Windows/System32/ContactApis.dll",
		"C:/Windows/System32/ContactHarvesterDS.dll",
		"C:/Windows/System32/container.dll",
		"C:/Windows/System32/containerdevicemanagement.dll",
		"C:/Windows/System32/containers",
		"C:/Windows/System32/ContainerSettingsProviders",
		"C:/Windows/System32/ContentDeliveryManager.Utilities.dll",
		"C:/Windows/System32/control.exe",
		"C:/Windows/System32/ControlLib.dll",
		"C:/Windows/System32/convert.exe",
		"C:/Windows/System32/convertvhd.exe",
		"C:/Windows/System32/coreaudiopolicymanagerext.dll",
		"C:/Windows/System32/coredpus.dll",
		"C:/Windows/System32/coredpussvr.exe",
		"C:/Windows/System32/coreglobconfig.dll",
		"C:/Windows/System32/CoreMas.dll",
		"C:/Windows/System32/CoreMessaging.dll",
		"C:/Windows/System32/CoreMmRes.dll",
		"C:/Windows/System32/CoreShell.dll",
		"C:/Windows/System32/CoreShellAPI.dll",
		"C:/Windows/System32/CoreShellExtFramework.dll",
		"C:/Windows/System32/CoreUIComponents.dll",
		"C:/Windows/System32/correngine.dll",
		"C:/Windows/System32/CourtesyEngine.dll",
		"C:/Windows/System32/CPFilters.dll",
		"C:/Windows/System32/CredDialogBroker.dll",
		"C:/Windows/System32/CredentialEnrollmentManager.exe",
		"C:/Windows/System32/CredentialEnrollmentManagerForUser.dll",
		"C:/Windows/System32/CredentialUIBroker.exe",
		"C:/Windows/System32/CredProv2faHelper.dll",
		"C:/Windows/System32/CredProvDataModel.dll",
		"C:/Windows/System32/CredProvHelper.dll",
		"C:/Windows/System32/credprovhost.dll",
		"C:/Windows/System32/credprovs.dll",
		"C:/Windows/System32/credprovslegacy.dll",
		"C:/Windows/System32/credssp.dll",
		"C:/Windows/System32/credui.dll",
		"C:/Windows/System32/credwiz.exe",
		"C:/Windows/System32/crypt32.dll",
		"C:/Windows/System32/cryptbase.dll",
		"C:/Windows/System32/cryptcatsvc.dll",
		"C:/Windows/System32/cryptdlg.dll",
		"C:/Windows/System32/cryptdll.dll",
		"C:/Windows/System32/cryptext.dll",
		"C:/Windows/System32/cryptnet.dll",
		"C:/Windows/System32/cryptngc.dll",
		"C:/Windows/System32/CryptoWinRT.dll",
		"C:/Windows/System32/cryptsp.dll",
		"C:/Windows/System32/cryptsvc.dll",
		"C:/Windows/System32/crypttpmeksvc.dll",
		"C:/Windows/System32/cryptui.dll",
		"C:/Windows/System32/cryptuiwizard.dll",
		"C:/Windows/System32/cryptxml.dll",
		"C:/Windows/System32/cs-CZ",
		"C:/Windows/System32/cscapi.dll",
		"C:/Windows/System32/cscdll.dll",
		"C:/Windows/System32/CscMig.dll",
		"C:/Windows/System32/cscobj.dll",
		"C:/Windows/System32/cscript.exe",
		"C:/Windows/System32/cscsvc.dll",
		"C:/Windows/System32/cscui.dll",
		"C:/Windows/System32/CSDeployRes.dll",
		"C:/Windows/System32/CspCellularSettings.dll",
		"C:/Windows/System32/csplte.dll",
		"C:/Windows/System32/CspProxy.dll",
		"C:/Windows/System32/csrr.rs",
		"C:/Windows/System32/csrsrv.dll",
		"C:/Windows/System32/csrss.exe",
		"C:/Windows/System32/csvde.exe",
		"C:/Windows/System32/CSystemEventsBrokerClient.dll",
		"C:/Windows/System32/ctfmon.exe",
		"C:/Windows/System32/cttune.exe",
		"C:/Windows/System32/cttunesvr.exe",
		"C:/Windows/System32/curl.exe",
		"C:/Windows/System32/CustomInstallExec.exe",
		"C:/Windows/System32/CustomShellHost.exe",
		"C:/Windows/System32/cuzzapi.dll",
		"C:/Windows/System32/cxcredprov.dll",
		"C:/Windows/System32/CXHProvisioningServer.dll",
		"C:/Windows/System32/C_037.NLS",
		"C:/Windows/System32/C_10000.NLS",
		"C:/Windows/System32/C_10001.NLS",
		"C:/Windows/System32/C_10002.NLS",
		"C:/Windows/System32/C_10003.NLS",
		"C:/Windows/System32/C_10004.NLS",
		"C:/Windows/System32/C_10005.NLS",
		"C:/Windows/System32/C_10006.NLS",
		"C:/Windows/System32/C_10007.NLS",
		"C:/Windows/System32/C_10008.NLS",
		"C:/Windows/System32/C_10010.NLS",
		"C:/Windows/System32/C_10017.NLS",
		"C:/Windows/System32/C_10021.NLS",
		"C:/Windows/System32/C_10029.NLS",
		"C:/Windows/System32/C_10079.NLS",
		"C:/Windows/System32/C_10081.NLS",
		"C:/Windows/System32/C_10082.NLS",
		"C:/Windows/System32/C_1026.NLS",
		"C:/Windows/System32/C_1047.NLS",
		"C:/Windows/System32/C_1140.NLS",
		"C:/Windows/System32/C_1141.NLS",
		"C:/Windows/System32/C_1142.NLS",
		"C:/Windows/System32/C_1143.NLS",
		"C:/Windows/System32/C_1144.NLS",
		"C:/Windows/System32/C_1145.NLS",
		"C:/Windows/System32/C_1146.NLS",
		"C:/Windows/System32/C_1147.NLS",
		"C:/Windows/System32/C_1148.NLS",
		"C:/Windows/System32/C_1149.NLS",
		"C:/Windows/System32/C_1250.NLS",
		"C:/Windows/System32/C_1251.NLS",
		"C:/Windows/System32/C_1252.NLS",
		"C:/Windows/System32/C_1253.NLS",
		"C:/Windows/System32/C_1254.NLS",
		"C:/Windows/System32/C_1255.NLS",
		"C:/Windows/System32/C_1256.NLS",
		"C:/Windows/System32/C_1257.NLS",
		"C:/Windows/System32/C_1258.NLS",
		"C:/Windows/System32/C_1361.NLS",
		"C:/Windows/System32/C_20000.NLS",
		"C:/Windows/System32/C_20001.NLS",
		"C:/Windows/System32/C_20002.NLS",
		"C:/Windows/System32/C_20003.NLS",
		"C:/Windows/System32/C_20004.NLS",
		"C:/Windows/System32/C_20005.NLS",
		"C:/Windows/System32/C_20105.NLS",
		"C:/Windows/System32/C_20106.NLS",
		"C:/Windows/System32/C_20107.NLS",
		"C:/Windows/System32/C_20108.NLS",
		"C:/Windows/System32/C_20127.NLS",
		"C:/Windows/System32/C_20261.NLS",
		"C:/Windows/System32/C_20269.NLS",
		"C:/Windows/System32/C_20273.NLS",
		"C:/Windows/System32/C_20277.NLS",
		"C:/Windows/System32/C_20278.NLS",
		"C:/Windows/System32/C_20280.NLS",
		"C:/Windows/System32/C_20284.NLS",
		"C:/Windows/System32/C_20285.NLS",
		"C:/Windows/System32/C_20290.NLS",
		"C:/Windows/System32/C_20297.NLS",
		"C:/Windows/System32/C_20420.NLS",
		"C:/Windows/System32/C_20423.NLS",
		"C:/Windows/System32/C_20424.NLS",
		"C:/Windows/System32/C_20833.NLS",
		"C:/Windows/System32/C_20838.NLS",
		"C:/Windows/System32/C_20866.NLS",
		"C:/Windows/System32/C_20871.NLS",
		"C:/Windows/System32/C_20880.NLS",
		"C:/Windows/System32/C_20905.NLS",
		"C:/Windows/System32/C_20924.NLS",
		"C:/Windows/System32/C_20932.NLS",
		"C:/Windows/System32/C_20936.NLS",
		"C:/Windows/System32/C_20949.NLS",
		"C:/Windows/System32/C_21025.NLS",
		"C:/Windows/System32/C_21027.NLS",
		"C:/Windows/System32/C_21866.NLS",
		"C:/Windows/System32/C_28591.NLS",
		"C:/Windows/System32/C_28592.NLS",
		"C:/Windows/System32/C_28593.NLS",
		"C:/Windows/System32/C_28594.NLS",
		"C:/Windows/System32/C_28595.NLS",
		"C:/Windows/System32/C_28596.NLS",
		"C:/Windows/System32/C_28597.NLS",
		"C:/Windows/System32/C_28598.NLS",
		"C:/Windows/System32/C_28599.NLS",
		"C:/Windows/System32/c_28603.nls",
		"C:/Windows/System32/C_28605.NLS",
		"C:/Windows/System32/C_437.NLS",
		"C:/Windows/System32/C_500.NLS",
		"C:/Windows/System32/C_708.NLS",
		"C:/Windows/System32/C_720.NLS",
		"C:/Windows/System32/C_737.NLS",
		"C:/Windows/System32/C_775.NLS",
		"C:/Windows/System32/C_850.NLS",
		"C:/Windows/System32/C_852.NLS",
		"C:/Windows/System32/C_855.NLS",
		"C:/Windows/System32/C_857.NLS",
		"C:/Windows/System32/C_858.NLS",
		"C:/Windows/System32/C_860.NLS",
		"C:/Windows/System32/C_861.NLS",
		"C:/Windows/System32/C_862.NLS",
		"C:/Windows/System32/C_863.NLS",
		"C:/Windows/System32/C_864.NLS",
		"C:/Windows/System32/C_865.NLS",
		"C:/Windows/System32/C_866.NLS",
		"C:/Windows/System32/C_869.NLS",
		"C:/Windows/System32/C_870.NLS",
		"C:/Windows/System32/C_874.NLS",
		"C:/Windows/System32/C_875.NLS",
		"C:/Windows/System32/C_932.NLS",
		"C:/Windows/System32/C_936.NLS",
		"C:/Windows/System32/C_949.NLS",
		"C:/Windows/System32/C_950.NLS",
		"C:/Windows/System32/C_G18030.DLL",
		"C:/Windows/System32/c_GSM7.DLL",
		"C:/Windows/System32/C_IS2022.DLL",
		"C:/Windows/System32/C_ISCII.DLL",
		"C:/Windows/System32/d2d1.dll",
		"C:/Windows/System32/d3d10.dll",
		"C:/Windows/System32/d3d10core.dll",
		"C:/Windows/System32/d3d10level9.dll",
		"C:/Windows/System32/d3d10ref.dll",
		"C:/Windows/System32/d3d10sdklayers.dll",
		"C:/Windows/System32/d3d10warp.dll",
		"C:/Windows/System32/d3d10_1.dll",
		"C:/Windows/System32/d3d10_1core.dll",
		"C:/Windows/System32/d3d11.dll",
		"C:/Windows/System32/d3d11on12.dll",
		"C:/Windows/System32/D3D12.dll",
		"C:/Windows/System32/D3D12Core.dll",
		"C:/Windows/System32/d3d8thk.dll",
		"C:/Windows/System32/d3d9.dll",
		"C:/Windows/System32/d3d9on12.dll",
		"C:/Windows/System32/D3DCompiler_33.dll",
		"C:/Windows/System32/D3DCompiler_34.dll",
		"C:/Windows/System32/D3DCompiler_35.dll",
		"C:/Windows/System32/D3DCompiler_36.dll",
		"C:/Windows/System32/D3DCompiler_37.dll",
		"C:/Windows/System32/D3DCompiler_38.dll",
		"C:/Windows/System32/D3DCompiler_39.dll",
		"C:/Windows/System32/D3DCompiler_40.dll",
		"C:/Windows/System32/D3DCompiler_41.dll",
		"C:/Windows/System32/D3DCompiler_42.dll",
		"C:/Windows/System32/D3DCompiler_43.dll",
		"C:/Windows/System32/D3DCompiler_47.dll",
		"C:/Windows/System32/d3dcsx_42.dll",
		"C:/Windows/System32/d3dcsx_43.dll",
		"C:/Windows/System32/d3dref9.dll",
		"C:/Windows/System32/D3DSCache.dll",
		"C:/Windows/System32/d3dx10.dll",
		"C:/Windows/System32/d3dx10_33.dll",
		"C:/Windows/System32/d3dx10_34.dll",
		"C:/Windows/System32/d3dx10_35.dll",
		"C:/Windows/System32/d3dx10_36.dll",
		"C:/Windows/System32/d3dx10_37.dll",
		"C:/Windows/System32/d3dx10_38.dll",
		"C:/Windows/System32/d3dx10_39.dll",
		"C:/Windows/System32/d3dx10_40.dll",
		"C:/Windows/System32/d3dx10_41.dll",
		"C:/Windows/System32/d3dx10_42.dll",
		"C:/Windows/System32/d3dx10_43.dll",
		"C:/Windows/System32/d3dx11_42.dll",
		"C:/Windows/System32/d3dx11_43.dll",
		"C:/Windows/System32/d3dx9_24.dll",
		"C:/Windows/System32/d3dx9_25.dll",
		"C:/Windows/System32/d3dx9_26.dll",
		"C:/Windows/System32/d3dx9_27.dll",
		"C:/Windows/System32/d3dx9_28.dll",
		"C:/Windows/System32/d3dx9_29.dll",
		"C:/Windows/System32/d3dx9_30.dll",
		"C:/Windows/System32/d3dx9_31.dll",
		"C:/Windows/System32/d3dx9_32.dll",
		"C:/Windows/System32/d3dx9_33.dll",
		"C:/Windows/System32/d3dx9_34.dll",
		"C:/Windows/System32/d3dx9_35.dll",
		"C:/Windows/System32/d3dx9_36.dll",
		"C:/Windows/System32/D3DX9_37.dll",
		"C:/Windows/System32/D3DX9_38.dll",
		"C:/Windows/System32/D3DX9_39.dll",
		"C:/Windows/System32/D3DX9_40.dll",
		"C:/Windows/System32/D3DX9_41.dll",
		"C:/Windows/System32/D3DX9_42.dll",
		"C:/Windows/System32/D3DX9_43.dll",
		"C:/Windows/System32/d4d78066-e6db-44b7-b5cd-2eb82dce620c_HyperV-ComputeLegacy.dll",
		"C:/Windows/System32/da-DK",
		"C:/Windows/System32/dab.dll",
		"C:/Windows/System32/dabapi.dll",
		"C:/Windows/System32/DAConn.dll",
		"C:/Windows/System32/dafAspInfraProvider.dll",
		"C:/Windows/System32/dafBth.dll",
		"C:/Windows/System32/DafDnsSd.dll",
		"C:/Windows/System32/dafDockingProvider.dll",
		"C:/Windows/System32/DAFESCL.dll",
		"C:/Windows/System32/DafGip.dll",
		"C:/Windows/System32/DAFIoT.dll",
		"C:/Windows/System32/DAFIPP.dll",
		"C:/Windows/System32/DAFMCP.dll",
		"C:/Windows/System32/dafpos.dll",
		"C:/Windows/System32/DafPrintProvider.dll",
		"C:/Windows/System32/dafupnp.dll",
		"C:/Windows/System32/dafWCN.dll",
		"C:/Windows/System32/dafWfdProvider.dll",
		"C:/Windows/System32/DAFWiProv.dll",
		"C:/Windows/System32/DAFWSD.dll",
		"C:/Windows/System32/DAMediaManager.dll",
		"C:/Windows/System32/DAMM.dll",
		"C:/Windows/System32/DaOtpCredentialProvider.dll",
		"C:/Windows/System32/das.dll",
		"C:/Windows/System32/dasHost.exe",
		"C:/Windows/System32/dataclen.dll",
		"C:/Windows/System32/DataExchange.dll",
		"C:/Windows/System32/DataExchangeHost.exe",
		"C:/Windows/System32/datamarketsvc.dll",
		"C:/Windows/System32/DataStoreCacheDumpTool.exe",
		"C:/Windows/System32/DataUsageHandlers.dll",
		"C:/Windows/System32/DataUsageLiveTileTask.exe",
		"C:/Windows/System32/datusage.dll",
		"C:/Windows/System32/davclnt.dll",
		"C:/Windows/System32/davhlpr.dll",
		"C:/Windows/System32/DavSyncProvider.dll",
		"C:/Windows/System32/daxexec.dll",
		"C:/Windows/System32/dbgcore.dll",
		"C:/Windows/System32/dbgeng.dll",
		"C:/Windows/System32/dbghelp.dll",
		"C:/Windows/System32/DbgModel.dll",
		"C:/Windows/System32/dbnetlib.dll",
		"C:/Windows/System32/dbnmpntw.dll",
		"C:/Windows/System32/dccw.exe",
		"C:/Windows/System32/dcdiag.exe",
		"C:/Windows/System32/dciman32.dll",
		"C:/Windows/System32/dcntel.dll",
		"C:/Windows/System32/dcomcnfg.exe",
		"C:/Windows/System32/dcomp.dll",
		"C:/Windows/System32/dcpromocmd.dll",
		"C:/Windows/System32/dcpromoui.dll",
		"C:/Windows/System32/dcsvc.dll",
		"C:/Windows/System32/DDACLSys.dll",
		"C:/Windows/System32/DdcAntiTheftApi.dll",
		"C:/Windows/System32/DdcClaimsApi.dll",
		"C:/Windows/System32/DdcComImplementationsDesktop.dll",
		"C:/Windows/System32/DDDS.dll",
		"C:/Windows/System32/DDFs",
		"C:/Windows/System32/ddisplay.dll",
		"C:/Windows/System32/ddodiag.exe",
		"C:/Windows/System32/DDOIProxy.dll",
		"C:/Windows/System32/DDORes.dll",
		"C:/Windows/System32/ddpchunk.dll",
		"C:/Windows/System32/ddptrace.dll",
		"C:/Windows/System32/ddputils.dll",
		"C:/Windows/System32/ddp_ps.dll",
		"C:/Windows/System32/ddraw.dll",
		"C:/Windows/System32/ddrawex.dll",
		"C:/Windows/System32/de-DE",
		"C:/Windows/System32/declaredconfiguration.dll",
		"C:/Windows/System32/DefaultAccountTile.png",
		"C:/Windows/System32/DefaultDeviceManager.dll",
		"C:/Windows/System32/DefaultHrtfs.bin",
		"C:/Windows/System32/DefaultPrinterProvider.dll",
		"C:/Windows/System32/DefaultQuestions.json",
		"C:/Windows/System32/Defrag.exe",
		"C:/Windows/System32/defragproxy.dll",
		"C:/Windows/System32/defragres.dll",
		"C:/Windows/System32/defragsvc.dll",
		"C:/Windows/System32/delegatorprovider.dll",
		"C:/Windows/System32/delegwiz.inf",
		"C:/Windows/System32/DeliveryOptimizationMIProv.mof",
		"C:/Windows/System32/DeliveryOptimizationMIProvUninstall.mof",
		"C:/Windows/System32/deploymentcsphelper.exe",
		"C:/Windows/System32/deploymentcsps.dll",
		"C:/Windows/System32/desk.cpl",
		"C:/Windows/System32/deskadp.dll",
		"C:/Windows/System32/deskmon.dll",
		"C:/Windows/System32/desktopimgdownldr.exe",
		"C:/Windows/System32/DesktopKeepOnToastImg.gif",
		"C:/Windows/System32/DesktopShellAppStateContract.dll",
		"C:/Windows/System32/DesktopShellExt.dll",
		"C:/Windows/System32/DesktopSpotlightToastIcon_Dark.png",
		"C:/Windows/System32/DesktopSpotlightToastIcon_Light.png",
		"C:/Windows/System32/DesktopSwitcherDataModel.dll",
		"C:/Windows/System32/DetailedReading-Default.xml",
		"C:/Windows/System32/DevDispItemProvider.dll",
		"C:/Windows/System32/DeveloperOptionsSettingsHandlers.dll",
		"C:/Windows/System32/devenum.dll",
		"C:/Windows/System32/deviceaccess.dll",
		"C:/Windows/System32/deviceassociation.dll",
		"C:/Windows/System32/DeviceCensus.exe",
		"C:/Windows/System32/DeviceCenter.dll",
		"C:/Windows/System32/DeviceCredential.dll",
		"C:/Windows/System32/DeviceCredentialDeployment.exe",
		"C:/Windows/System32/DeviceDirectoryClient.dll",
		"C:/Windows/System32/DeviceDisplayStatusManager.dll",
		"C:/Windows/System32/DeviceDriverRetrievalClient.dll",
		"C:/Windows/System32/DeviceEject.exe",
		"C:/Windows/System32/DeviceElementSource.dll",
		"C:/Windows/System32/DeviceEnroller.exe",
		"C:/Windows/System32/DeviceFlows.DataModel.dll",
		"C:/Windows/System32/DeviceMetadataRetrievalClient.dll",
		"C:/Windows/System32/devicengccredprov.dll",
		"C:/Windows/System32/DevicePairing.dll",
		"C:/Windows/System32/DevicePairingExperienceMEM.dll",
		"C:/Windows/System32/DevicePairingFolder.dll",
		"C:/Windows/System32/DevicePairingProxy.dll",
		"C:/Windows/System32/DevicePairingWizard.exe",
		"C:/Windows/System32/DeviceProperties.exe",
		"C:/Windows/System32/DeviceReactivation.dll",
		"C:/Windows/System32/deviceregistration.dll",
		"C:/Windows/System32/DeviceSetupManager.dll",
		"C:/Windows/System32/DeviceSetupManagerAPI.dll",
		"C:/Windows/System32/DeviceSetupStatusProvider.dll",
		"C:/Windows/System32/DevicesFlowBroker.dll",
		"C:/Windows/System32/DeviceSoftwareInstallationClient.dll",
		"C:/Windows/System32/DeviceUpdateAgent.dll",
		"C:/Windows/System32/DeviceUpdateCenterCsp.dll",
		"C:/Windows/System32/DeviceUxRes.dll",
		"C:/Windows/System32/devinv.dll",
		"C:/Windows/System32/devmgmt.msc",
		"C:/Windows/System32/devmgr.dll",
		"C:/Windows/System32/DevModeRunAsUserConfig.msc",
		"C:/Windows/System32/devobj.dll",
		"C:/Windows/System32/DevPropMgr.dll",
		"C:/Windows/System32/DevQueryBroker.dll",
		"C:/Windows/System32/devrtl.dll",
		"C:/Windows/System32/dfdts.dll",
		"C:/Windows/System32/DFDWiz.exe",
		"C:/Windows/System32/dfrgui.exe",
		"C:/Windows/System32/dfscli.dll",
		"C:/Windows/System32/dfshim.dll",
		"C:/Windows/System32/DfsShlEx.dll",
		"C:/Windows/System32/dggpext.dll",
		"C:/Windows/System32/dhcpcmonitor.dll",
		"C:/Windows/System32/dhcpcore.dll",
		"C:/Windows/System32/dhcpcore6.dll",
		"C:/Windows/System32/dhcpcsvc.dll",
		"C:/Windows/System32/dhcpcsvc6.dll",
		"C:/Windows/System32/dhcpsapi.dll",
		"C:/Windows/System32/DiagCpl.dll",
		"C:/Windows/System32/diagnosticdataquery.dll",
		"C:/Windows/System32/DiagnosticDataSettings.dll",
		"C:/Windows/System32/DiagnosticInvoker.dll",
		"C:/Windows/System32/DiagnosticLogCSP.dll",
		"C:/Windows/System32/diagperf.dll",
		"C:/Windows/System32/DiagSvc.dll",
		"C:/Windows/System32/DiagSvcs",
		"C:/Windows/System32/diagtrack.dll",
		"C:/Windows/System32/dialclient.dll",
		"C:/Windows/System32/dialer.exe",
		"C:/Windows/System32/DialogBlockerProc.dll",
		"C:/Windows/System32/DialogBlockingManager.dll",
		"C:/Windows/System32/DialogBlockingService.dll",
		"C:/Windows/System32/dialserver.dll",
		"C:/Windows/System32/DictationManager.dll",
		"C:/Windows/System32/difxapi.dll",
		"C:/Windows/System32/dimsjob.dll",
		"C:/Windows/System32/dimsroam.dll",
		"C:/Windows/System32/dinput.dll",
		"C:/Windows/System32/dinput8.dll",
		"C:/Windows/System32/Direct2DDesktop.dll",
		"C:/Windows/System32/directmanipulation.dll",
		"C:/Windows/System32/directml.dll",
		"C:/Windows/System32/directxdatabaseupdater.exe",
		"C:/Windows/System32/discan.dll",
		"C:/Windows/System32/diskmgmt.msc",
		"C:/Windows/System32/diskpart.exe",
		"C:/Windows/System32/diskperf.exe",
		"C:/Windows/System32/diskraid.exe",
		"C:/Windows/System32/DiskSnapshot.conf",
		"C:/Windows/System32/DiskSnapshot.exe",
		"C:/Windows/System32/Dism",
		"C:/Windows/System32/Dism.exe",
		"C:/Windows/System32/DismApi.dll",
		"C:/Windows/System32/DispBroker.Desktop.dll",
		"C:/Windows/System32/DispBroker.dll",
		"C:/Windows/System32/dispdiag.exe",
		"C:/Windows/System32/dispex.dll",
		"C:/Windows/System32/Display.dll",
		"C:/Windows/System32/DisplayManager.dll",
		"C:/Windows/System32/DisplaySwitch.exe",
		"C:/Windows/System32/DisplaySystemToastIcon.contrast-white.png",
		"C:/Windows/System32/DisplaySystemToastIcon.png",
		"C:/Windows/System32/djctq.rs",
		"C:/Windows/System32/djoin.exe",
		"C:/Windows/System32/dllhost.exe",
		"C:/Windows/System32/dllhst3g.exe",
		"C:/Windows/System32/dlnashext.dll",
		"C:/Windows/System32/DMAlertListener.ProxyStub.dll",
		"C:/Windows/System32/DmApiSetExtImplDesktop.dll",
		"C:/Windows/System32/DMAppsRes.dll",
		"C:/Windows/System32/dmcertinst.exe",
		"C:/Windows/System32/dmcfghost.exe",
		"C:/Windows/System32/dmcfgutils.dll",
		"C:/Windows/System32/dmclient.exe",
		"C:/Windows/System32/dmcmnutils.dll",
		"C:/Windows/System32/dmcommandlineutils.dll",
		"C:/Windows/System32/dmcsps.dll",
		"C:/Windows/System32/dmdlgs.dll",
		"C:/Windows/System32/dmdskmgr.dll",
		"C:/Windows/System32/dmdskres.dll",
		"C:/Windows/System32/dmdskres2.dll",
		"C:/Windows/System32/dmenrollengine.dll",
		"C:/Windows/System32/dmenterprisediagnostics.dll",
		"C:/Windows/System32/dmintf.dll",
		"C:/Windows/System32/dmiso8601utils.dll",
		"C:/Windows/System32/dmloader.dll",
		"C:/Windows/System32/DmNotificationBroker.exe",
		"C:/Windows/System32/dmocx.dll",
		"C:/Windows/System32/dmoleaututils.dll",
		"C:/Windows/System32/DmOmaCpMo.exe",
		"C:/Windows/System32/dmprocessxmlfiltered.dll",
		"C:/Windows/System32/dmpushproxy.dll",
		"C:/Windows/System32/DMPushRouterCore.dll",
		"C:/Windows/System32/DMRCDecoder.dll",
		"C:/Windows/System32/DMRServer.dll",
		"C:/Windows/System32/dmsynth.dll",
		"C:/Windows/System32/dmusic.dll",
		"C:/Windows/System32/dmutil.dll",
		"C:/Windows/System32/dmvdsitf.dll",
		"C:/Windows/System32/dmview.ocx",
		"C:/Windows/System32/dmwappushsvc.dll",
		"C:/Windows/System32/dmwmicsp.dll",
		"C:/Windows/System32/dmxmlhelputils.dll",
		"C:/Windows/System32/dnsapi.dll",
		"C:/Windows/System32/dnscacheugc.exe",
		"C:/Windows/System32/dnscmmc.dll",
		"C:/Windows/System32/dnsext.dll",
		"C:/Windows/System32/dnshc.dll",
		"C:/Windows/System32/dnsrslvr.dll",
		"C:/Windows/System32/Docking.VirtualInput.dll",
		"C:/Windows/System32/DockInterface.ProxyStub.dll",
		"C:/Windows/System32/docprop.dll",
		"C:/Windows/System32/DocumentPerformanceEvents.dll",
		"C:/Windows/System32/domadmin.dll",
		"C:/Windows/System32/domain.msc",
		"C:/Windows/System32/domgmt.dll",
		"C:/Windows/System32/dosettings.dll",
		"C:/Windows/System32/doskey.exe",
		"C:/Windows/System32/dosvc.dll",
		"C:/Windows/System32/dot3api.dll",
		"C:/Windows/System32/dot3cfg.dll",
		"C:/Windows/System32/Dot3Conn.dll",
		"C:/Windows/System32/dot3dlg.dll",
		"C:/Windows/System32/dot3gpclnt.dll",
		"C:/Windows/System32/dot3gpui.dll",
		"C:/Windows/System32/dot3hc.dll",
		"C:/Windows/System32/dot3mm.dll",
		"C:/Windows/System32/dot3msm.dll",
		"C:/Windows/System32/dot3svc.dll",
		"C:/Windows/System32/dot3ui.dll",
		"C:/Windows/System32/downlevel",
		"C:/Windows/System32/dpapi.dll",
		"C:/Windows/System32/dpapimig.exe",
		"C:/Windows/System32/dpapiprovider.dll",
		"C:/Windows/System32/dpapisrv.dll",
		"C:/Windows/System32/DpiScaling.exe",
		"C:/Windows/System32/dpnaddr.dll",
		"C:/Windows/System32/dpnathlp.dll",
		"C:/Windows/System32/dpnet.dll",
		"C:/Windows/System32/dpnhpast.dll",
		"C:/Windows/System32/dpnhupnp.dll",
		"C:/Windows/System32/dpnlobby.dll",
		"C:/Windows/System32/dpnsvr.exe",
		"C:/Windows/System32/dps.dll",
		"C:/Windows/System32/dpx.dll",
		"C:/Windows/System32/DragDropExperienceDataExchangeDelegated.dll",
		"C:/Windows/System32/driverquery.exe",
		"C:/Windows/System32/drivers",
		"C:/Windows/System32/DriverState",
		"C:/Windows/System32/DriverStore",
		"C:/Windows/System32/drprov.dll",
		"C:/Windows/System32/drt.dll",
		"C:/Windows/System32/DrtmAuthTxt.wim",
		"C:/Windows/System32/drtprov.dll",
		"C:/Windows/System32/drttransport.dll",
		"C:/Windows/System32/drvinst.exe",
		"C:/Windows/System32/drvsetup.dll",
		"C:/Windows/System32/DRVSTORE",
		"C:/Windows/System32/drvstore.dll",
		"C:/Windows/System32/dsa.msc",
		"C:/Windows/System32/dsac.exe",
		"C:/Windows/System32/dsac.exe.config",
		"C:/Windows/System32/dsacls.exe",
		"C:/Windows/System32/dsacn.dll",
		"C:/Windows/System32/dsadd.exe",
		"C:/Windows/System32/dsadmin.dll",
		"C:/Windows/System32/dsauth.dll",
		"C:/Windows/System32/dsc",
		"C:/Windows/System32/DscCore.dll",
		"C:/Windows/System32/DscCoreConfProv.dll",
		"C:/Windows/System32/dsclient.dll",
		"C:/Windows/System32/dscproxy.dll",
		"C:/Windows/System32/DscTimer.dll",
		"C:/Windows/System32/dsdbutil.exe",
		"C:/Windows/System32/DsDeployRes.dll",
		"C:/Windows/System32/dsdmo.dll",
		"C:/Windows/System32/dsget.exe",
		"C:/Windows/System32/dskquota.dll",
		"C:/Windows/System32/dskquoui.dll",
		"C:/Windows/System32/dsmgmt.exe",
		"C:/Windows/System32/dsmod.exe",
		"C:/Windows/System32/dsmove.exe",
		"C:/Windows/System32/DsmUserTask.exe",
		"C:/Windows/System32/dsound.dll",
		"C:/Windows/System32/dsparse.dll",
		"C:/Windows/System32/dsprop.dll",
		"C:/Windows/System32/dsquery.dll",
		"C:/Windows/System32/dsquery.exe",
		"C:/Windows/System32/dsreg.dll",
		"C:/Windows/System32/dsregcmd.exe",
		"C:/Windows/System32/dsregtask.dll",
		"C:/Windows/System32/dsrm.exe",
		"C:/Windows/System32/dsrole.dll",
		"C:/Windows/System32/dssec.dat",
		"C:/Windows/System32/dssec.dll",
		"C:/Windows/System32/dssenh.dll",
		"C:/Windows/System32/dssite.msc",
		"C:/Windows/System32/dssvc.dll",
		"C:/Windows/System32/dstokenclean.exe",
		"C:/Windows/System32/Dsui.dll",
		"C:/Windows/System32/dsuiext.dll",
		"C:/Windows/System32/dsuiwiz.dll",
		"C:/Windows/System32/dswave.dll",
		"C:/Windows/System32/dtsh.dll",
		"C:/Windows/System32/DTUHandler.exe",
		"C:/Windows/System32/DTUHandlerPS.dll",
		"C:/Windows/System32/DuCsps.dll",
		"C:/Windows/System32/DucUpdateAgent.dll",
		"C:/Windows/System32/dui70.dll",
		"C:/Windows/System32/duser.dll",
		"C:/Windows/System32/dusmapi.dll",
		"C:/Windows/System32/dusmsvc.dll",
		"C:/Windows/System32/dusmtask.exe",
		"C:/Windows/System32/dvdplay.exe",
		"C:/Windows/System32/dwm.exe",
		"C:/Windows/System32/dwmapi.dll",
		"C:/Windows/System32/dwmcore.dll",
		"C:/Windows/System32/dwmghost.dll",
		"C:/Windows/System32/dwminit.dll",
		"C:/Windows/System32/dwmredir.dll",
		"C:/Windows/System32/dwmscene.dll",
		"C:/Windows/System32/DWrite.dll",
		"C:/Windows/System32/DWWIN.EXE",
		"C:/Windows/System32/DXCore.dll",
		"C:/Windows/System32/dxdiag.exe",
		"C:/Windows/System32/dxdiagn.dll",
		"C:/Windows/System32/dxgi.dll",
		"C:/Windows/System32/dxgiadaptercache.exe",
		"C:/Windows/System32/dxgwdi.dll",
		"C:/Windows/System32/dxilconv.dll",
		"C:/Windows/System32/dxmasf.dll",
		"C:/Windows/System32/DXP.dll",
		"C:/Windows/System32/dxpps.dll",
		"C:/Windows/System32/Dxpserver.exe",
		"C:/Windows/System32/DxpTaskSync.dll",
		"C:/Windows/System32/dxtmsft.dll",
		"C:/Windows/System32/dxtrans.dll",
		"C:/Windows/System32/dxva2.dll",
		"C:/Windows/System32/DynamicLong.bin",
		"C:/Windows/System32/DynamicMedium.bin",
		"C:/Windows/System32/DynamicShort.bin",
		"C:/Windows/System32/dynamoapi.dll",
		"C:/Windows/System32/EAMProgressHandler.dll",
		"C:/Windows/System32/Eap3Host.exe",
		"C:/Windows/System32/eapp3hst.dll",
		"C:/Windows/System32/eappcfg.dll",
		"C:/Windows/System32/eappcfgui.dll",
		"C:/Windows/System32/eappgnui.dll",
		"C:/Windows/System32/eapphost.dll",
		"C:/Windows/System32/eappprxy.dll",
		"C:/Windows/System32/eapprovp.dll",
		"C:/Windows/System32/eapputil.dll",
		"C:/Windows/System32/eapsimextdesktop.dll",
		"C:/Windows/System32/eapsvc.dll",
		"C:/Windows/System32/EapTeapAuth.dll",
		"C:/Windows/System32/EapTeapConfig.dll",
		"C:/Windows/System32/EapTeapExt.dll",
		"C:/Windows/System32/easconsent.dll",
		"C:/Windows/System32/EaseOfAccessDialog.exe",
		"C:/Windows/System32/easinvoker.exe",
		"C:/Windows/System32/easinvoker.proxystub.dll",
		"C:/Windows/System32/EASPolicyManagerBrokerHost.exe",
		"C:/Windows/System32/EasPolicyManagerBrokerPS.dll",
		"C:/Windows/System32/easwrt.dll",
		"C:/Windows/System32/edgeangle.dll",
		"C:/Windows/System32/EdgeContent.dll",
		"C:/Windows/System32/edgehtml.dll",
		"C:/Windows/System32/edgeIso.dll",
		"C:/Windows/System32/EdgeManager.dll",
		"C:/Windows/System32/EditBufferTestHook.dll",
		"C:/Windows/System32/EditionUpgradeHelper.dll",
		"C:/Windows/System32/EditionUpgradeManagerObj.dll",
		"C:/Windows/System32/edpauditapi.dll",
		"C:/Windows/System32/EDPCleanup.exe",
		"C:/Windows/System32/edpcsp.dll",
		"C:/Windows/System32/edpnotify.exe",
		"C:/Windows/System32/edptask.dll",
		"C:/Windows/System32/edputil.dll",
		"C:/Windows/System32/EduPrintProv.exe",
		"C:/Windows/System32/eeprov.dll",
		"C:/Windows/System32/eeutil.dll",
		"C:/Windows/System32/efsadu.dll",
		"C:/Windows/System32/efscore.dll",
		"C:/Windows/System32/efsext.dll",
		"C:/Windows/System32/efslsaext.dll",
		"C:/Windows/System32/efssvc.dll",
		"C:/Windows/System32/efsui.exe",
		"C:/Windows/System32/efsutil.dll",
		"C:/Windows/System32/efswrt.dll",
		"C:/Windows/System32/EhStorAPI.dll",
		"C:/Windows/System32/EhStorAuthn.exe",
		"C:/Windows/System32/EhStorPwdMgr.dll",
		"C:/Windows/System32/EhStorShell.dll",
		"C:/Windows/System32/el-GR",
		"C:/Windows/System32/els.dll",
		"C:/Windows/System32/ELSCore.dll",
		"C:/Windows/System32/elshyph.dll",
		"C:/Windows/System32/elslad.dll",
		"C:/Windows/System32/elsTrans.dll",
		"C:/Windows/System32/EM.exe",
		"C:/Windows/System32/EmailApis.dll",
		"C:/Windows/System32/embeddedmodesvc.dll",
		"C:/Windows/System32/embeddedmodesvcapi.dll",
		"C:/Windows/System32/EmojiDS.dll",
		"C:/Windows/System32/en",
		"C:/Windows/System32/en-GB",
		"C:/Windows/System32/en-US",
		"C:/Windows/System32/encapi.dll",
		"C:/Windows/System32/energy.dll",
		"C:/Windows/System32/energyprov.dll",
		"C:/Windows/System32/energytask.dll",
		"C:/Windows/System32/enrollmentapi.dll",
		"C:/Windows/System32/EnterpriseAPNCsp.dll",
		"C:/Windows/System32/EnterpriseAppMgmtClient.dll",
		"C:/Windows/System32/EnterpriseAppMgmtSvc.dll",
		"C:/Windows/System32/EnterpriseAppVMgmtCSP.dll",
		"C:/Windows/System32/enterprisecsps.dll",
		"C:/Windows/System32/EnterpriseDesktopAppMgmtCSP.dll",
		"C:/Windows/System32/enterpriseetw.dll",
		"C:/Windows/System32/EnterpriseModernAppMgmtCSP.dll",
		"C:/Windows/System32/enterpriseresourcemanager.dll",
		"C:/Windows/System32/EoAExperiences.exe",
		"C:/Windows/System32/eqossnap.dll",
		"C:/Windows/System32/ErrorDetails.dll",
		"C:/Windows/System32/ErrorDetailsCore.dll",
		"C:/Windows/System32/es-ES",
		"C:/Windows/System32/es-MX",
		"C:/Windows/System32/es.dll",
		"C:/Windows/System32/EsclProtocol.dll",
		"C:/Windows/System32/EsclScan.dll",
		"C:/Windows/System32/EsclWiaDriver.dll",
		"C:/Windows/System32/EsdSip.dll",
		"C:/Windows/System32/esent.dll",
		"C:/Windows/System32/esentprf.dll",
		"C:/Windows/System32/esentutl.exe",
		"C:/Windows/System32/esevss.dll",
		"C:/Windows/System32/eShims.dll",
		"C:/Windows/System32/esrb.rs",
		"C:/Windows/System32/et-EE",
		"C:/Windows/System32/EthernetMediaManager.dll",
		"C:/Windows/System32/ETWCoreUIComponentsResources.dll",
		"C:/Windows/System32/ETWESEProviderResources.dll",
		"C:/Windows/System32/EtwRundown.dll",
		"C:/Windows/System32/eudcedit.exe",
		"C:/Windows/System32/eUICCsCSP.dll",
		"C:/Windows/System32/EventAggregation.dll",
		"C:/Windows/System32/eventcls.dll",
		"C:/Windows/System32/eventcreate.exe",
		"C:/Windows/System32/EventViewer_EventDetails.xsl",
		"C:/Windows/System32/eventvwr.exe",
		"C:/Windows/System32/eventvwr.msc",
		"C:/Windows/System32/evr.dll",
		"C:/Windows/System32/ExecModelClient.dll",
		"C:/Windows/System32/execmodelproxy.dll",
		"C:/Windows/System32/expand.exe",
		"C:/Windows/System32/ExplorerFrame.dll",
		"C:/Windows/System32/ExSMime.dll",
		"C:/Windows/System32/extrac32.exe",
		"C:/Windows/System32/ExtrasXmlParser.dll",
		"C:/Windows/System32/F12",
		"C:/Windows/System32/f3ahvoas.dll",
		"C:/Windows/System32/f989b52d-f928-44a3-9bf1-bf0c1da6a0d6_HyperV-DeviceVirtualization.dll",
		"C:/Windows/System32/facecredentialprovider.dll",
		"C:/Windows/System32/Facilitator.dll",
		"C:/Windows/System32/Family.Authentication.dll",
		"C:/Windows/System32/Family.Cache.dll",
		"C:/Windows/System32/Family.Client.dll",
		"C:/Windows/System32/Family.SyncEngine.dll",
		"C:/Windows/System32/FamilySafetyExt.dll",
		"C:/Windows/System32/Faultrep.dll",
		"C:/Windows/System32/FaxPrinterInstaller.dll",
		"C:/Windows/System32/fc.exe",
		"C:/Windows/System32/fclip.exe",
		"C:/Windows/System32/fcon.dll",
		"C:/Windows/System32/fdBth.dll",
		"C:/Windows/System32/fdBthProxy.dll",
		"C:/Windows/System32/FdDevQuery.dll",
		"C:/Windows/System32/fde.dll",
		"C:/Windows/System32/fdeploy.dll",
		"C:/Windows/System32/fdPHost.dll",
		"C:/Windows/System32/fdPnp.dll",
		"C:/Windows/System32/fdprint.dll",
		"C:/Windows/System32/fdProxy.dll",
		"C:/Windows/System32/FDResPub.dll",
		"C:/Windows/System32/fdSSDP.dll",
		"C:/Windows/System32/fdWCN.dll",
		"C:/Windows/System32/fdWNet.dll",
		"C:/Windows/System32/fdWSD.dll",
		"C:/Windows/System32/FeatureToastBulldogImg.png",
		"C:/Windows/System32/FeatureToastDlpImg.png",
		"C:/Windows/System32/feclient.dll",
		"C:/Windows/System32/ff-Adlm-SN",
		"C:/Windows/System32/ffbroker.dll",
		"C:/Windows/System32/fhcat.dll",
		"C:/Windows/System32/fhcfg.dll",
		"C:/Windows/System32/fhcleanup.dll",
		"C:/Windows/System32/fhcpl.dll",
		"C:/Windows/System32/fhengine.dll",
		"C:/Windows/System32/fhevents.dll",
		"C:/Windows/System32/fhlisten.dll",
		"C:/Windows/System32/fhmanagew.exe",
		"C:/Windows/System32/fhsettingsprovider.dll",
		"C:/Windows/System32/fhshl.dll",
		"C:/Windows/System32/fhsrchapi.dll",
		"C:/Windows/System32/fhsrchph.dll",
		"C:/Windows/System32/fhsvc.dll",
		"C:/Windows/System32/fhsvcctl.dll",
		"C:/Windows/System32/fhtask.dll",
		"C:/Windows/System32/fhuxadapter.dll",
		"C:/Windows/System32/fhuxapi.dll",
		"C:/Windows/System32/fhuxcommon.dll",
		"C:/Windows/System32/fhuxgraphics.dll",
		"C:/Windows/System32/fhuxpresentation.dll",
		"C:/Windows/System32/fi-FI",
		"C:/Windows/System32/fidocredprov.dll",
		"C:/Windows/System32/FileAppxStreamingDataSource.dll",
		"C:/Windows/System32/FileHistory.exe",
		"C:/Windows/System32/filemgmt.dll",
		"C:/Windows/System32/FilterDS.dll",
		"C:/Windows/System32/find.exe",
		"C:/Windows/System32/findnetprinters.dll",
		"C:/Windows/System32/findstr.exe",
		"C:/Windows/System32/finger.exe",
		"C:/Windows/System32/fingerprintcredential.dll",
		"C:/Windows/System32/Firewall.cpl",
		"C:/Windows/System32/FirewallAPI.dll",
		"C:/Windows/System32/FirewallControlPanel.dll",
		"C:/Windows/System32/fixmapi.exe",
		"C:/Windows/System32/FlightSettings.dll",
		"C:/Windows/System32/fltLib.dll",
		"C:/Windows/System32/fltMC.exe",
		"C:/Windows/System32/FluencyDS.dll",
		"C:/Windows/System32/fmapi.dll",
		"C:/Windows/System32/fmifs.dll",
		"C:/Windows/System32/fms.dll",
		"C:/Windows/System32/FNTCACHE.DAT",
		"C:/Windows/System32/FntCache.dll",
		"C:/Windows/System32/fodhelper.exe",
		"C:/Windows/System32/Fondue.exe",
		"C:/Windows/System32/fontdrvhost.exe",
		"C:/Windows/System32/fontext.dll",
		"C:/Windows/System32/FontGlyphAnimator.dll",
		"C:/Windows/System32/fontgroupsoverride.dll",
		"C:/Windows/System32/FontProvider.dll",
		"C:/Windows/System32/fontsub.dll",
		"C:/Windows/System32/fontview.exe",
		"C:/Windows/System32/forfiles.exe",
		"C:/Windows/System32/format.com",
		"C:/Windows/System32/fpb.rs",
		"C:/Windows/System32/fphc.dll",
		"C:/Windows/System32/fr-CA",
		"C:/Windows/System32/fr-FR",
		"C:/Windows/System32/framedyn.dll",
		"C:/Windows/System32/framedynos.dll",
		"C:/Windows/System32/FrameServer.dll",
		"C:/Windows/System32/FrameServerClient.dll",
		"C:/Windows/System32/frprov.dll",
		"C:/Windows/System32/fsavailux.exe",
		"C:/Windows/System32/FSDeployRes.dll",
		"C:/Windows/System32/FsIso.exe",
		"C:/Windows/System32/fsmgmt.msc",
		"C:/Windows/System32/FsNVSDeviceSource.dll",
		"C:/Windows/System32/fsquirt.exe",
		"C:/Windows/System32/FssmInst.dll",
		"C:/Windows/System32/fssmres.dll",
		"C:/Windows/System32/fsutil.exe",
		"C:/Windows/System32/fsutilext.dll",
		"C:/Windows/System32/fthsvc.dll",
		"C:/Windows/System32/ftp.exe",
		"C:/Windows/System32/fundisc.dll",
		"C:/Windows/System32/fveapi.dll",
		"C:/Windows/System32/fveapibase.dll",
		"C:/Windows/System32/fvecerts.dll",
		"C:/Windows/System32/fvecpl.dll",
		"C:/Windows/System32/fvenotify.exe",
		"C:/Windows/System32/fveprompt.exe",
		"C:/Windows/System32/fveskybackup.dll",
		"C:/Windows/System32/fveui.dll",
		"C:/Windows/System32/fvewiz.dll",
		"C:/Windows/System32/fwbase.dll",
		"C:/Windows/System32/fwcfg.dll",
		"C:/Windows/System32/fwmdmcsp.dll",
		"C:/Windows/System32/fwpolicyiomgr.dll",
		"C:/Windows/System32/FWPUCLNT.DLL",
		"C:/Windows/System32/FwRemoteSvr.dll",
		"C:/Windows/System32/FXSAPI.dll",
		"C:/Windows/System32/FXSCOM.dll",
		"C:/Windows/System32/FXSCOMEX.dll",
		"C:/Windows/System32/FXSCOMPOSE.dll",
		"C:/Windows/System32/FXSCOMPOSERES.dll",
		"C:/Windows/System32/FXSCOVER.exe",
		"C:/Windows/System32/FXSEVENT.dll",
		"C:/Windows/System32/FXSMON.dll",
		"C:/Windows/System32/FXSRESM.dll",
		"C:/Windows/System32/FXSROUTE.dll",
		"C:/Windows/System32/FXSST.dll",
		"C:/Windows/System32/FXSSVC.exe",
		"C:/Windows/System32/FXST30.dll",
		"C:/Windows/System32/FXSTIFF.dll",
		"C:/Windows/System32/FxsTmp",
		"C:/Windows/System32/FXSUNATD.exe",
		"C:/Windows/System32/FXSUTILITY.dll",
		"C:/Windows/System32/g711codc.ax",
		"C:/Windows/System32/GameBarPresenceWriter.exe",
		"C:/Windows/System32/GameBarPresenceWriter.proxy.dll",
		"C:/Windows/System32/GameChatOverlayExt.dll",
		"C:/Windows/System32/GameChatTranscription.dll",
		"C:/Windows/System32/GameInput.dll",
		"C:/Windows/System32/GameInputInbox.dll",
		"C:/Windows/System32/GameInputSvc.exe",
		"C:/Windows/System32/gamemode.dll",
		"C:/Windows/System32/GamePanel.exe",
		"C:/Windows/System32/GamePanelExternalHook.dll",
		"C:/Windows/System32/gamestreamingext.dll",
		"C:/Windows/System32/GameSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/GameSystemToastIcon.png",
		"C:/Windows/System32/gameux.dll",
		"C:/Windows/System32/gamingtcui.dll",
		"C:/Windows/System32/gatherNetworkInfo.vbs",
		"C:/Windows/System32/gb2312.uce",
		"C:/Windows/System32/gcdef.dll",
		"C:/Windows/System32/gdi32.dll",
		"C:/Windows/System32/gdi32full.dll",
		"C:/Windows/System32/GdiPlus.dll",
		"C:/Windows/System32/generaltel.dll",
		"C:/Windows/System32/GenValObj.exe",
		"C:/Windows/System32/Geocommon.dll",
		"C:/Windows/System32/Geolocation.dll",
		"C:/Windows/System32/getmac.exe",
		"C:/Windows/System32/getuname.dll",
		"C:/Windows/System32/glmf32.dll",
		"C:/Windows/System32/globinputhost.dll",
		"C:/Windows/System32/glu32.dll",
		"C:/Windows/System32/gmsaclient.dll",
		"C:/Windows/System32/gns.dll",
		"C:/Windows/System32/gpapi.dll",
		"C:/Windows/System32/GPCSEWrapperCsp.dll",
		"C:/Windows/System32/gpedit.dll",
		"C:/Windows/System32/gpedit.msc",
		"C:/Windows/System32/gpfixup.exe",
		"C:/Windows/System32/gpmc.msc",
		"C:/Windows/System32/gpme.dll",
		"C:/Windows/System32/gpme.msc",
		"C:/Windows/System32/gpmgmt.dll",
		"C:/Windows/System32/GPOAdmin.dll",
		"C:/Windows/System32/GPOAdminCommon.dll",
		"C:/Windows/System32/GPOAdminCustom.dll",
		"C:/Windows/System32/gppref.dll",
		"C:/Windows/System32/gpprefbr.dll",
		"C:/Windows/System32/gpprefcl.dll",
		"C:/Windows/System32/gpprefcn.dll",
		"C:/Windows/System32/gpprnext.dll",
		"C:/Windows/System32/gpregistrybrowser.dll",
		"C:/Windows/System32/gpresult.exe",
		"C:/Windows/System32/GPRSoP.dll",
		"C:/Windows/System32/gpscript.dll",
		"C:/Windows/System32/gpscript.exe",
		"C:/Windows/System32/gpsvc.dll",
		"C:/Windows/System32/gptedit.msc",
		"C:/Windows/System32/gptext.dll",
		"C:/Windows/System32/gpupdate.exe",
		"C:/Windows/System32/gpupvdev.dll",
		"C:/Windows/System32/GraphicsCapture.dll",
		"C:/Windows/System32/GraphicsPerfSvc.dll",
		"C:/Windows/System32/grb.rs",
		"C:/Windows/System32/Groupinghc.dll",
		"C:/Windows/System32/GroupPolicy",
		"C:/Windows/System32/GroupPolicyUsers",
		"C:/Windows/System32/grpconv.exe",
		"C:/Windows/System32/hal.dll",
		"C:/Windows/System32/HalExtIntcLpioDMA.dll",
		"C:/Windows/System32/HalExtPL080.dll",
		"C:/Windows/System32/HandwritingSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/HandwritingSystemToastIcon.png",
		"C:/Windows/System32/hascsp.dll",
		"C:/Windows/System32/HashtagDS.dll",
		"C:/Windows/System32/hbaapi.dll",
		"C:/Windows/System32/hcproviders.dll",
		"C:/Windows/System32/hcsdiag.exe",
		"C:/Windows/System32/HdcpHandler.dll",
		"C:/Windows/System32/hdwwiz.cpl",
		"C:/Windows/System32/hdwwiz.exe",
		"C:/Windows/System32/he-IL",
		"C:/Windows/System32/HeadphoneSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/HeadphoneSystemToastIcon.png",
		"C:/Windows/System32/HeadsetSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/HeadsetSystemToastIcon.png",
		"C:/Windows/System32/HealthSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/HealthSystemToastIcon.png",
		"C:/Windows/System32/HeatCore.dll",
		"C:/Windows/System32/help.exe",
		"C:/Windows/System32/HelpPaneProxy.dll",
		"C:/Windows/System32/hgcpl.dll",
		"C:/Windows/System32/hgprint.dll",
		"C:/Windows/System32/hhctrl.ocx",
		"C:/Windows/System32/hhsetup.dll",
		"C:/Windows/System32/hid.dll",
		"C:/Windows/System32/HidCfu.dll",
		"C:/Windows/System32/hidclass.sys",
		"C:/Windows/System32/hidparse.sys",
		"C:/Windows/System32/hidphone.tsp",
		"C:/Windows/System32/hidserv.dll",
		"C:/Windows/System32/hidusb.sys",
		"C:/Windows/System32/hlink.dll",
		"C:/Windows/System32/hmkd.dll",
		"C:/Windows/System32/hnetcfg.dll",
		"C:/Windows/System32/HNetCfgClient.dll",
		"C:/Windows/System32/hnetmon.dll",
		"C:/Windows/System32/hnsdiag.exe",
		"C:/Windows/System32/hnsproxy.dll",
		"C:/Windows/System32/HOSTNAME.EXE",
		"C:/Windows/System32/HostNetSvc.dll",
		"C:/Windows/System32/hotplug.dll",
		"C:/Windows/System32/hr-HR",
		"C:/Windows/System32/HrtfApo.dll",
		"C:/Windows/System32/html.iec",
		"C:/Windows/System32/httpapi.dll",
		"C:/Windows/System32/httpprxc.dll",
		"C:/Windows/System32/httpprxm.dll",
		"C:/Windows/System32/httpprxp.dll",
		"C:/Windows/System32/HttpsDataSource.dll",
		"C:/Windows/System32/htui.dll",
		"C:/Windows/System32/hu-HU",
		"C:/Windows/System32/hvax64.exe",
		"C:/Windows/System32/hvhostsvc.dll",
		"C:/Windows/System32/hvix64.exe",
		"C:/Windows/System32/hvloader.dll",
		"C:/Windows/System32/hvsievaluator.exe",
		"C:/Windows/System32/hvsigpext.dll",
		"C:/Windows/System32/HvsiManagementApi.dll",
		"C:/Windows/System32/HvSocket.dll",
		"C:/Windows/System32/IA2ComProxy.dll",
		"C:/Windows/System32/ias",
		"C:/Windows/System32/ias.dll",
		"C:/Windows/System32/iasacct.dll",
		"C:/Windows/System32/iasads.dll",
		"C:/Windows/System32/iasdatastore.dll",
		"C:/Windows/System32/iashlpr.dll",
		"C:/Windows/System32/IasMigPlugin.dll",
		"C:/Windows/System32/iasnap.dll",
		"C:/Windows/System32/iaspolcy.dll",
		"C:/Windows/System32/iasrad.dll",
		"C:/Windows/System32/iasrecst.dll",
		"C:/Windows/System32/iassam.dll",
		"C:/Windows/System32/iassdo.dll",
		"C:/Windows/System32/iassvcs.dll",
		"C:/Windows/System32/icacls.exe",
		"C:/Windows/System32/icfupgd.dll",
		"C:/Windows/System32/icm32.dll",
		"C:/Windows/System32/icmp.dll",
		"C:/Windows/System32/icmui.dll",
		"C:/Windows/System32/IconCodecService.dll",
		"C:/Windows/System32/IcsEntitlementHost.exe",
		"C:/Windows/System32/icsigd.dll",
		"C:/Windows/System32/icsunattend.exe",
		"C:/Windows/System32/icsvc.dll",
		"C:/Windows/System32/icsvcext.dll",
		"C:/Windows/System32/icsxml",
		"C:/Windows/System32/icu.dll",
		"C:/Windows/System32/icuin.dll",
		"C:/Windows/System32/icuuc.dll",
		"C:/Windows/System32/IdCtrls.dll",
		"C:/Windows/System32/ideograf.uce",
		"C:/Windows/System32/IdListen.dll",
		"C:/Windows/System32/idndl.dll",
		"C:/Windows/System32/IDStore.dll",
		"C:/Windows/System32/ie4uinit.exe",
		"C:/Windows/System32/ie4ushowIE.exe",
		"C:/Windows/System32/IEAdvpack.dll",
		"C:/Windows/System32/ieapfltr.dll",
		"C:/Windows/System32/iedkcs32.dll",
		"C:/Windows/System32/ieframe.dll",
		"C:/Windows/System32/iemigplugin.dll",
		"C:/Windows/System32/iepeers.dll",
		"C:/Windows/System32/ieproxy.dll",
		"C:/Windows/System32/iernonce.dll",
		"C:/Windows/System32/iertutil.dll",
		"C:/Windows/System32/IESettingSync.exe",
		"C:/Windows/System32/iesetup.dll",
		"C:/Windows/System32/iesysprep.dll",
		"C:/Windows/System32/ieui.dll",
		"C:/Windows/System32/ieuinit.inf",
		"C:/Windows/System32/ieUnatt.exe",
		"C:/Windows/System32/iexpress.exe",
		"C:/Windows/System32/ifmon.dll",
		"C:/Windows/System32/ifsutil.dll",
		"C:/Windows/System32/ifsutilx.dll",
		"C:/Windows/System32/igdDiag.dll",
		"C:/Windows/System32/IHDS.dll",
		"C:/Windows/System32/ihvrilproxy.dll",
		"C:/Windows/System32/IKEEXT.DLL",
		"C:/Windows/System32/imaadp32.acm",
		"C:/Windows/System32/imagehlp.dll",
		"C:/Windows/System32/imageres.dll",
		"C:/Windows/System32/imagesp1.dll",
		"C:/Windows/System32/imapi.dll",
		"C:/Windows/System32/imapi2.dll",
		"C:/Windows/System32/imapi2fs.dll",
		"C:/Windows/System32/IME",
		"C:/Windows/System32/imgutil.dll",
		"C:/Windows/System32/imm32.dll",
		"C:/Windows/System32/immersivetpmvscmgrsvr.exe",
		"C:/Windows/System32/ImplatSetup.dll",
		"C:/Windows/System32/IndexedDbLegacy.dll",
		"C:/Windows/System32/inetcomm.dll",
		"C:/Windows/System32/inetcpl.cpl",
		"C:/Windows/System32/inetmib1.dll",
		"C:/Windows/System32/inetpp.dll",
		"C:/Windows/System32/inetppui.dll",
		"C:/Windows/System32/INETRES.dll",
		"C:/Windows/System32/inetsrv",
		"C:/Windows/System32/InfDefaultInstall.exe",
		"C:/Windows/System32/InkEd.dll",
		"C:/Windows/System32/InkObjCore.dll",
		"C:/Windows/System32/InprocLogger.dll",
		"C:/Windows/System32/input.dll",
		"C:/Windows/System32/InputCloudStore.dll",
		"C:/Windows/System32/InputController.dll",
		"C:/Windows/System32/InputHost.dll",
		"C:/Windows/System32/InputInjectionBroker.dll",
		"C:/Windows/System32/InputLocaleManager.dll",
		"C:/Windows/System32/InputMethod",
		"C:/Windows/System32/InputService.dll",
		"C:/Windows/System32/InputSwitch.dll",
		"C:/Windows/System32/InputSwitchToastHandler.exe",
		"C:/Windows/System32/InputSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/InputSystemToastIcon.png",
		"C:/Windows/System32/inseng.dll",
		"C:/Windows/System32/InstallService.dll",
		"C:/Windows/System32/InstallServiceTasks.dll",
		"C:/Windows/System32/IntegratedServicesRegionPolicySet.json",
		"C:/Windows/System32/intel_gfx_api-x64.dll",
		"C:/Windows/System32/internetmail.dll",
		"C:/Windows/System32/InternetMailCsp.dll",
		"C:/Windows/System32/intl.cpl",
		"C:/Windows/System32/invagent.dll",
		"C:/Windows/System32/iologmsg.dll",
		"C:/Windows/System32/IoTAssignedAccessLockFramework.dll",
		"C:/Windows/System32/iotstartup.exe",
		"C:/Windows/System32/ipamapi.dll",
		"C:/Windows/System32/ipconfig.exe",
		"C:/Windows/System32/IPELoggingDictationHelper.dll",
		"C:/Windows/System32/IPHLPAPI.DLL",
		"C:/Windows/System32/iphlpsvc.dll",
		"C:/Windows/System32/Ipmi",
		"C:/Windows/System32/ipnathlp.dll",
		"C:/Windows/System32/IpNatHlpClient.dll",
		"C:/Windows/System32/IppCommon.dll",
		"C:/Windows/System32/IppCommonProxy.dll",
		"C:/Windows/System32/iprtprio.dll",
		"C:/Windows/System32/iprtrmgr.dll",
		"C:/Windows/System32/ipsecsnp.dll",
		"C:/Windows/System32/IPSECSVC.DLL",
		"C:/Windows/System32/ipsmsnap.dll",
		"C:/Windows/System32/ipxlatcfg.dll",
		"C:/Windows/System32/iri.dll",
		"C:/Windows/System32/irprops.cpl",
		"C:/Windows/System32/iscsicli.exe",
		"C:/Windows/System32/iscsicpl.dll",
		"C:/Windows/System32/iscsicpl.exe",
		"C:/Windows/System32/iscsidsc.dll",
		"C:/Windows/System32/iscsied.dll",
		"C:/Windows/System32/iscsiexe.dll",
		"C:/Windows/System32/iscsilog.dll",
		"C:/Windows/System32/iscsium.dll",
		"C:/Windows/System32/iscsiwmi.dll",
		"C:/Windows/System32/iscsiwmiv2.dll",
		"C:/Windows/System32/ISM.dll",
		"C:/Windows/System32/isoburn.exe",
		"C:/Windows/System32/it-IT",
		"C:/Windows/System32/itircl.dll",
		"C:/Windows/System32/itss.dll",
		"C:/Windows/System32/iuilp.dll",
		"C:/Windows/System32/iumbase.dll",
		"C:/Windows/System32/iumcrypt.dll",
		"C:/Windows/System32/iumdll.dll",
		"C:/Windows/System32/IumSdk.dll",
		"C:/Windows/System32/iyuv_32.dll",
		"C:/Windows/System32/ja-jp",
		"C:/Windows/System32/JavaScriptCollectionAgent.dll",
		"C:/Windows/System32/JHI64.dll",
		"C:/Windows/System32/joinproviderol.dll",
		"C:/Windows/System32/joinutil.dll",
		"C:/Windows/System32/joy.cpl",
		"C:/Windows/System32/JpMapControl.dll",
		"C:/Windows/System32/jpndecoder.dll",
		"C:/Windows/System32/jpninputrouter.dll",
		"C:/Windows/System32/jpnranker.dll",
		"C:/Windows/System32/JpnServiceDS.dll",
		"C:/Windows/System32/jscript.dll",
		"C:/Windows/System32/jscript9.dll",
		"C:/Windows/System32/jscript9diag.dll",
		"C:/Windows/System32/jsproxy.dll",
		"C:/Windows/System32/kanji_1.uce",
		"C:/Windows/System32/kanji_2.uce",
		"C:/Windows/System32/kbd101.dll",
		"C:/Windows/System32/kbd101a.dll",
		"C:/Windows/System32/kbd101b.dll",
		"C:/Windows/System32/kbd101c.dll",
		"C:/Windows/System32/kbd103.dll",
		"C:/Windows/System32/kbd106.dll",
		"C:/Windows/System32/kbd106n.dll",
		"C:/Windows/System32/KBDA1.DLL",
		"C:/Windows/System32/KBDA2.DLL",
		"C:/Windows/System32/KBDA3.DLL",
		"C:/Windows/System32/KBDADLM.DLL",
		"C:/Windows/System32/KBDAL.DLL",
		"C:/Windows/System32/KBDARME.DLL",
		"C:/Windows/System32/kbdarmph.dll",
		"C:/Windows/System32/kbdarmty.dll",
		"C:/Windows/System32/KBDARMW.DLL",
		"C:/Windows/System32/kbdax2.dll",
		"C:/Windows/System32/KBDAZE.DLL",
		"C:/Windows/System32/KBDAZEL.DLL",
		"C:/Windows/System32/KBDAZST.DLL",
		"C:/Windows/System32/KBDBASH.DLL",
		"C:/Windows/System32/KBDBE.DLL",
		"C:/Windows/System32/KBDBENE.DLL",
		"C:/Windows/System32/KBDBGPH.DLL",
		"C:/Windows/System32/KBDBGPH1.DLL",
		"C:/Windows/System32/KBDBHC.DLL",
		"C:/Windows/System32/KBDBLR.DLL",
		"C:/Windows/System32/KBDBR.DLL",
		"C:/Windows/System32/KBDBU.DLL",
		"C:/Windows/System32/KBDBUG.DLL",
		"C:/Windows/System32/KBDBULG.DLL",
		"C:/Windows/System32/KBDCA.DLL",
		"C:/Windows/System32/KBDCAN.DLL",
		"C:/Windows/System32/KBDCHER.DLL",
		"C:/Windows/System32/KBDCHERP.DLL",
		"C:/Windows/System32/KBDCR.DLL",
		"C:/Windows/System32/KBDCZ.DLL",
		"C:/Windows/System32/KBDCZ1.DLL",
		"C:/Windows/System32/KBDCZ2.DLL",
		"C:/Windows/System32/KBDDA.DLL",
		"C:/Windows/System32/KBDDIV1.DLL",
		"C:/Windows/System32/KBDDIV2.DLL",
		"C:/Windows/System32/KBDDV.DLL",
		"C:/Windows/System32/KBDDZO.DLL",
		"C:/Windows/System32/KBDES.DLL",
		"C:/Windows/System32/KBDEST.DLL",
		"C:/Windows/System32/KBDFA.DLL",
		"C:/Windows/System32/kbdfar.dll",
		"C:/Windows/System32/KBDFC.DLL",
		"C:/Windows/System32/KBDFI.DLL",
		"C:/Windows/System32/KBDFI1.DLL",
		"C:/Windows/System32/KBDFO.DLL",
		"C:/Windows/System32/KBDFR.DLL",
		"C:/Windows/System32/KBDFTHRK.DLL",
		"C:/Windows/System32/KBDGAE.DLL",
		"C:/Windows/System32/KBDGEO.DLL",
		"C:/Windows/System32/kbdgeoer.dll",
		"C:/Windows/System32/kbdgeome.dll",
		"C:/Windows/System32/kbdgeooa.dll",
		"C:/Windows/System32/kbdgeoqw.dll",
		"C:/Windows/System32/KBDGKL.DLL",
		"C:/Windows/System32/KBDGN.DLL",
		"C:/Windows/System32/KBDGR.DLL",
		"C:/Windows/System32/KBDGR1.DLL",
		"C:/Windows/System32/KBDGRLND.DLL",
		"C:/Windows/System32/KBDGTHC.DLL",
		"C:/Windows/System32/KBDHAU.DLL",
		"C:/Windows/System32/KBDHAW.DLL",
		"C:/Windows/System32/KBDHE.DLL",
		"C:/Windows/System32/KBDHE220.DLL",
		"C:/Windows/System32/KBDHE319.DLL",
		"C:/Windows/System32/KBDHEB.DLL",
		"C:/Windows/System32/kbdhebl3.dll",
		"C:/Windows/System32/KBDHELA2.DLL",
		"C:/Windows/System32/KBDHELA3.DLL",
		"C:/Windows/System32/KBDHEPT.DLL",
		"C:/Windows/System32/KBDHU.DLL",
		"C:/Windows/System32/KBDHU1.DLL",
		"C:/Windows/System32/kbdibm02.dll",
		"C:/Windows/System32/KBDIBO.DLL",
		"C:/Windows/System32/KBDIC.DLL",
		"C:/Windows/System32/KBDINASA.DLL",
		"C:/Windows/System32/KBDINBE1.DLL",
		"C:/Windows/System32/KBDINBE2.DLL",
		"C:/Windows/System32/KBDINBEN.DLL",
		"C:/Windows/System32/KBDINDEV.DLL",
		"C:/Windows/System32/KBDINEN.DLL",
		"C:/Windows/System32/KBDINGUJ.DLL",
		"C:/Windows/System32/KBDINHIN.DLL",
		"C:/Windows/System32/KBDINKAN.DLL",
		"C:/Windows/System32/KBDINMAL.DLL",
		"C:/Windows/System32/KBDINMAR.DLL",
		"C:/Windows/System32/KBDINORI.DLL",
		"C:/Windows/System32/KBDINPUN.DLL",
		"C:/Windows/System32/KBDINTAM.DLL",
		"C:/Windows/System32/KBDINTEL.DLL",
		"C:/Windows/System32/KBDINUK2.DLL",
		"C:/Windows/System32/KBDIR.DLL",
		"C:/Windows/System32/KBDIT.DLL",
		"C:/Windows/System32/KBDIT142.DLL",
		"C:/Windows/System32/KBDIULAT.DLL",
		"C:/Windows/System32/KBDJAV.DLL",
		"C:/Windows/System32/KBDJPN.DLL",
		"C:/Windows/System32/KBDKAZ.DLL",
		"C:/Windows/System32/KBDKHMR.DLL",
		"C:/Windows/System32/KBDKNI.DLL",
		"C:/Windows/System32/KBDKOR.DLL",
		"C:/Windows/System32/KBDKURD.DLL",
		"C:/Windows/System32/KBDKYR.DLL",
		"C:/Windows/System32/KBDLA.DLL",
		"C:/Windows/System32/KBDLAO.DLL",
		"C:/Windows/System32/kbdlisub.dll",
		"C:/Windows/System32/kbdlisus.dll",
		"C:/Windows/System32/kbdlk41a.dll",
		"C:/Windows/System32/KBDLT.DLL",
		"C:/Windows/System32/KBDLT1.DLL",
		"C:/Windows/System32/KBDLT2.DLL",
		"C:/Windows/System32/KBDLV.DLL",
		"C:/Windows/System32/KBDLV1.DLL",
		"C:/Windows/System32/KBDLVST.DLL",
		"C:/Windows/System32/KBDMAC.DLL",
		"C:/Windows/System32/KBDMACST.DLL",
		"C:/Windows/System32/KBDMAORI.DLL",
		"C:/Windows/System32/KBDMLT47.DLL",
		"C:/Windows/System32/KBDMLT48.DLL",
		"C:/Windows/System32/KBDMON.DLL",
		"C:/Windows/System32/KBDMONMO.DLL",
		"C:/Windows/System32/KBDMONST.DLL",
		"C:/Windows/System32/KBDMYAN.DLL",
		"C:/Windows/System32/KBDNE.DLL",
		"C:/Windows/System32/kbdnec.dll",
		"C:/Windows/System32/kbdnec95.dll",
		"C:/Windows/System32/kbdnecat.dll",
		"C:/Windows/System32/kbdnecnt.dll",
		"C:/Windows/System32/KBDNEPR.DLL",
		"C:/Windows/System32/kbdnko.dll",
		"C:/Windows/System32/KBDNO.DLL",
		"C:/Windows/System32/KBDNO1.DLL",
		"C:/Windows/System32/KBDNSO.DLL",
		"C:/Windows/System32/KBDNTL.DLL",
		"C:/Windows/System32/KBDOGHAM.DLL",
		"C:/Windows/System32/KBDOLCH.DLL",
		"C:/Windows/System32/KBDOLDIT.DLL",
		"C:/Windows/System32/KBDOSA.DLL",
		"C:/Windows/System32/KBDOSM.DLL",
		"C:/Windows/System32/KBDPASH.DLL",
		"C:/Windows/System32/kbdphags.dll",
		"C:/Windows/System32/KBDPL.DLL",
		"C:/Windows/System32/KBDPL1.DLL",
		"C:/Windows/System32/KBDPO.DLL",
		"C:/Windows/System32/KBDRO.DLL",
		"C:/Windows/System32/KBDROPR.DLL",
		"C:/Windows/System32/KBDROST.DLL",
		"C:/Windows/System32/KBDRU.DLL",
		"C:/Windows/System32/KBDRU1.DLL",
		"C:/Windows/System32/KBDRUM.DLL",
		"C:/Windows/System32/KBDSF.DLL",
		"C:/Windows/System32/KBDSG.DLL",
		"C:/Windows/System32/KBDSL.DLL",
		"C:/Windows/System32/KBDSL1.DLL",
		"C:/Windows/System32/KBDSMSFI.DLL",
		"C:/Windows/System32/KBDSMSNO.DLL",
		"C:/Windows/System32/KBDSN1.DLL",
		"C:/Windows/System32/KBDSORA.DLL",
		"C:/Windows/System32/KBDSOREX.DLL",
		"C:/Windows/System32/KBDSORS1.DLL",
		"C:/Windows/System32/KBDSORST.DLL",
		"C:/Windows/System32/KBDSP.DLL",
		"C:/Windows/System32/KBDSW.DLL",
		"C:/Windows/System32/KBDSW09.DLL",
		"C:/Windows/System32/KBDSYR1.DLL",
		"C:/Windows/System32/KBDSYR2.DLL",
		"C:/Windows/System32/KBDTAILE.DLL",
		"C:/Windows/System32/KBDTAJIK.DLL",
		"C:/Windows/System32/KBDTAM99.DLL",
		"C:/Windows/System32/KBDTAT.DLL",
		"C:/Windows/System32/KBDTH0.DLL",
		"C:/Windows/System32/KBDTH1.DLL",
		"C:/Windows/System32/KBDTH2.DLL",
		"C:/Windows/System32/KBDTH3.DLL",
		"C:/Windows/System32/KBDTIFI.DLL",
		"C:/Windows/System32/KBDTIFI2.DLL",
		"C:/Windows/System32/KBDTIPRC.DLL",
		"C:/Windows/System32/KBDTIPRD.DLL",
		"C:/Windows/System32/KBDTT102.DLL",
		"C:/Windows/System32/KBDTUF.DLL",
		"C:/Windows/System32/KBDTUQ.DLL",
		"C:/Windows/System32/KBDTURME.DLL",
		"C:/Windows/System32/KBDTZM.DLL",
		"C:/Windows/System32/KBDUGHR.DLL",
		"C:/Windows/System32/KBDUGHR1.DLL",
		"C:/Windows/System32/KBDUK.DLL",
		"C:/Windows/System32/KBDUKX.DLL",
		"C:/Windows/System32/KBDUR.DLL",
		"C:/Windows/System32/KBDUR1.DLL",
		"C:/Windows/System32/KBDURDU.DLL",
		"C:/Windows/System32/KBDUS.DLL",
		"C:/Windows/System32/KBDUSA.DLL",
		"C:/Windows/System32/KBDUSL.DLL",
		"C:/Windows/System32/KBDUSR.DLL",
		"C:/Windows/System32/KBDUSX.DLL",
		"C:/Windows/System32/KBDUZB.DLL",
		"C:/Windows/System32/KBDVNTC.DLL",
		"C:/Windows/System32/KBDWOL.DLL",
		"C:/Windows/System32/KBDYAK.DLL",
		"C:/Windows/System32/KBDYBA.DLL",
		"C:/Windows/System32/KBDYCC.DLL",
		"C:/Windows/System32/KBDYCL.DLL",
		"C:/Windows/System32/kd.dll",
		"C:/Windows/System32/kdcom.dll",
		"C:/Windows/System32/kdcpw.dll",
		"C:/Windows/System32/kdhvcom.dll",
		"C:/Windows/System32/kdnet.dll",
		"C:/Windows/System32/kdnet_uart16550.dll",
		"C:/Windows/System32/KdsCli.dll",
		"C:/Windows/System32/kdstub.dll",
		"C:/Windows/System32/kdusb.dll",
		"C:/Windows/System32/kd_02_10df.dll",
		"C:/Windows/System32/kd_02_10ec.dll",
		"C:/Windows/System32/kd_02_1137.dll",
		"C:/Windows/System32/kd_02_14e4.dll",
		"C:/Windows/System32/kd_02_15b3.dll",
		"C:/Windows/System32/kd_02_1969.dll",
		"C:/Windows/System32/kd_02_19a2.dll",
		"C:/Windows/System32/kd_02_1af4.dll",
		"C:/Windows/System32/kd_02_8086.dll",
		"C:/Windows/System32/kd_07_1415.dll",
		"C:/Windows/System32/kd_0C_8086.dll",
		"C:/Windows/System32/keepaliveprovider.dll",
		"C:/Windows/System32/KerbClientShared.dll",
		"C:/Windows/System32/kerberos.dll",
		"C:/Windows/System32/kernel.appcore.dll",
		"C:/Windows/System32/kernel32.dll",
		"C:/Windows/System32/KernelBase.dll",
		"C:/Windows/System32/KeyboardFilterCore.dll",
		"C:/Windows/System32/KeyboardFilterManager.dll",
		"C:/Windows/System32/KeyboardFilterShim.dll",
		"C:/Windows/System32/KeyboardFilterSvc.dll",
		"C:/Windows/System32/KeyboardSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/KeyboardSystemToastIcon.png",
		"C:/Windows/System32/KeyCredMgr.dll",
		"C:/Windows/System32/keyiso.dll",
		"C:/Windows/System32/keymgr.dll",
		"C:/Windows/System32/KeywordDetectorMsftSidAdapter.dll",
		"C:/Windows/System32/Keywords",
		"C:/Windows/System32/klist.exe",
		"C:/Windows/System32/kmddsp.tsp",
		"C:/Windows/System32/KnobsCore.dll",
		"C:/Windows/System32/KnobsCsp.dll",
		"C:/Windows/System32/ko-KR",
		"C:/Windows/System32/korean.uce",
		"C:/Windows/System32/ksetup.exe",
		"C:/Windows/System32/ksproxy.ax",
		"C:/Windows/System32/kstvtune.ax",
		"C:/Windows/System32/ksuser.dll",
		"C:/Windows/System32/Kswdmcap.ax",
		"C:/Windows/System32/ksxbar.ax",
		"C:/Windows/System32/ktmutil.exe",
		"C:/Windows/System32/ktmw32.dll",
		"C:/Windows/System32/l2gpstore.dll",
		"C:/Windows/System32/l2nacp.dll",
		"C:/Windows/System32/L2SecHC.dll",
		"C:/Windows/System32/l3codeca.acm",
		"C:/Windows/System32/l3codecp.acm",
		"C:/Windows/System32/label.exe",
		"C:/Windows/System32/LangCleanupSysprepAction.dll",
		"C:/Windows/System32/LanguageComponentsInstaller.dll",
		"C:/Windows/System32/LanguageComponentsInstallerComHandler.exe",
		"C:/Windows/System32/LanguageOverlayServer.dll",
		"C:/Windows/System32/LanguageOverlayUtil.dll",
		"C:/Windows/System32/LanguagePackDiskCleanup.dll",
		"C:/Windows/System32/LanguagePackManagementCSP.dll",
		"C:/Windows/System32/LAPRXY.DLL",
		"C:/Windows/System32/laps.dll",
		"C:/Windows/System32/lapscsp.dll",
		"C:/Windows/System32/LaptopPlugInToastImg.gif",
		"C:/Windows/System32/LargeRoom.bin",
		"C:/Windows/System32/LaunchTM.exe",
		"C:/Windows/System32/LaunchWinApp.exe",
		"C:/Windows/System32/LbfoAdmin.exe",
		"C:/Windows/System32/LbfoAdminLib.dll",
		"C:/Windows/System32/lcphrase.tbl",
		"C:/Windows/System32/lcptr.tbl",
		"C:/Windows/System32/LdaCx2.dll",
		"C:/Windows/System32/ldifde.exe",
		"C:/Windows/System32/ldp.exe",
		"C:/Windows/System32/LegacyNetUX.dll",
		"C:/Windows/System32/LegacyNetUXHost.exe",
		"C:/Windows/System32/LegacySystemSettings.dll",
		"C:/Windows/System32/lfsvc.dll",
		"C:/Windows/System32/libcrypto.dll",
		"C:/Windows/System32/libmfxhw64.dll",
		"C:/Windows/System32/libomp140.x86_64.dll",
		"C:/Windows/System32/libomp140d.x86_64.dll",
		"C:/Windows/System32/libvpl.dll",
		"C:/Windows/System32/license.rtf",
		"C:/Windows/System32/LicenseManager.dll",
		"C:/Windows/System32/LicenseManagerApi.dll",
		"C:/Windows/System32/LicenseManagerShellext.exe",
		"C:/Windows/System32/LicenseManagerSvc.dll",
		"C:/Windows/System32/Licenses",
		"C:/Windows/System32/LicensingCSP.dll",
		"C:/Windows/System32/licensingdiag.exe",
		"C:/Windows/System32/LicensingDiagSpp.dll",
		"C:/Windows/System32/LicensingUI.exe",
		"C:/Windows/System32/LicensingWinRT.dll",
		"C:/Windows/System32/licmgr10.dll",
		"C:/Windows/System32/linkinfo.dll",
		"C:/Windows/System32/ListSvc.dll",
		"C:/Windows/System32/lltdapi.dll",
		"C:/Windows/System32/lltdres.dll",
		"C:/Windows/System32/lltdsvc.dll",
		"C:/Windows/System32/lmhsvc.dll",
		"C:/Windows/System32/loadperf.dll",
		"C:/Windows/System32/locale.nls",
		"C:/Windows/System32/localsec.dll",
		"C:/Windows/System32/localspl.dll",
		"C:/Windows/System32/localui.dll",
		"C:/Windows/System32/LocationApi.dll",
		"C:/Windows/System32/LocationFramework.dll",
		"C:/Windows/System32/LocationFrameworkInternalPS.dll",
		"C:/Windows/System32/LocationFrameworkPS.dll",
		"C:/Windows/System32/LocationNotificationWindows.exe",
		"C:/Windows/System32/LocationWinPalMisc.dll",
		"C:/Windows/System32/Locator.exe",
		"C:/Windows/System32/LockAppBroker.dll",
		"C:/Windows/System32/LockAppHost.exe",
		"C:/Windows/System32/LockController.dll",
		"C:/Windows/System32/LockHostingFramework.dll",
		"C:/Windows/System32/LockScreenContent.dll",
		"C:/Windows/System32/LockScreenContentHost.dll",
		"C:/Windows/System32/LockScreenContentServer.exe",
		"C:/Windows/System32/LockScreenData.dll",
		"C:/Windows/System32/lodctr.exe",
		"C:/Windows/System32/logagent.exe",
		"C:/Windows/System32/LogFiles",
		"C:/Windows/System32/loghours.dll",
		"C:/Windows/System32/LogiLDA.DLL",
		"C:/Windows/System32/logman.exe",
		"C:/Windows/System32/logoff.exe",
		"C:/Windows/System32/logoncli.dll",
		"C:/Windows/System32/LogonController.dll",
		"C:/Windows/System32/LogonUI.exe",
		"C:/Windows/System32/lpasvc.dll",
		"C:/Windows/System32/lpk.dll",
		"C:/Windows/System32/lpkinstall.exe",
		"C:/Windows/System32/lpksetup.exe",
		"C:/Windows/System32/lpksetupproxyserv.dll",
		"C:/Windows/System32/lpremove.exe",
		"C:/Windows/System32/LsaIso.exe",
		"C:/Windows/System32/lsasrv.dll",
		"C:/Windows/System32/lsass.exe",
		"C:/Windows/System32/LSCSHostPolicy.dll",
		"C:/Windows/System32/lsm.dll",
		"C:/Windows/System32/lsmproxy.dll",
		"C:/Windows/System32/lstelemetry.dll",
		"C:/Windows/System32/lt-LT",
		"C:/Windows/System32/luainstall.dll",
		"C:/Windows/System32/luiapi.dll",
		"C:/Windows/System32/lusrmgr.msc",
		"C:/Windows/System32/lv-LV",
		"C:/Windows/System32/lxss",
		"C:/Windows/System32/lz32.dll",
		"C:/Windows/System32/l_intl.nls",
		"C:/Windows/System32/madrid.dll",
		"C:/Windows/System32/Magnification.dll",
		"C:/Windows/System32/Magnify.exe",
		"C:/Windows/System32/MailContactsCalendarSync",
		"C:/Windows/System32/main.cpl",
		"C:/Windows/System32/MaintenanceUI.dll",
		"C:/Windows/System32/makecab.exe",
		"C:/Windows/System32/manage-bde.exe",
		"C:/Windows/System32/manage-bde.wsf",
		"C:/Windows/System32/ManageCI.dll",
		"C:/Windows/System32/MapConfiguration.dll",
		"C:/Windows/System32/MapControlCore.dll",
		"C:/Windows/System32/MapControlStringsRes.dll",
		"C:/Windows/System32/MapGeocoder.dll",
		"C:/Windows/System32/mapi32.dll",
		"C:/Windows/System32/mapistub.dll",
		"C:/Windows/System32/MapRouter.dll",
		"C:/Windows/System32/MapsBtSvc.dll",
		"C:/Windows/System32/MapsBtSvcProxy.dll",
		"C:/Windows/System32/MapsCSP.dll",
		"C:/Windows/System32/MapsStore.dll",
		"C:/Windows/System32/mapstoasttask.dll",
		"C:/Windows/System32/mapsupdatetask.dll",
		"C:/Windows/System32/mavinject.exe",
		"C:/Windows/System32/MbaeApi.dll",
		"C:/Windows/System32/MbaeApiPublic.dll",
		"C:/Windows/System32/MbaeParserTask.exe",
		"C:/Windows/System32/MbaeXmlParser.dll",
		"C:/Windows/System32/mblctr.exe",
		"C:/Windows/System32/MBMediaManager.dll",
		"C:/Windows/System32/MBR2GPT.EXE",
		"C:/Windows/System32/mbsmsapi.dll",
		"C:/Windows/System32/mbussdapi.dll",
		"C:/Windows/System32/mcbuilder.exe",
		"C:/Windows/System32/MCCSEngineShared.dll",
		"C:/Windows/System32/MCCSPal.dll",
		"C:/Windows/System32/mciavi32.dll",
		"C:/Windows/System32/mcicda.dll",
		"C:/Windows/System32/mciqtz32.dll",
		"C:/Windows/System32/mciseq.dll",
		"C:/Windows/System32/mciwave.dll",
		"C:/Windows/System32/McpManagementProxy.dll",
		"C:/Windows/System32/McpManagementService.dll",
		"C:/Windows/System32/MCRecvSrc.dll",
		"C:/Windows/System32/mcupdate_AuthenticAMD.dll",
		"C:/Windows/System32/mcupdate_GenuineIntel.dll",
		"C:/Windows/System32/MDEServer.exe",
		"C:/Windows/System32/MDMAgent.exe",
		"C:/Windows/System32/MDMAppInstaller.exe",
		"C:/Windows/System32/MdmCommon.dll",
		"C:/Windows/System32/MdmDiagnostics.dll",
		"C:/Windows/System32/MdmDiagnosticsTool.exe",
		"C:/Windows/System32/mdminst.dll",
		"C:/Windows/System32/mdmlocalmanagement.dll",
		"C:/Windows/System32/mdmmigrator.dll",
		"C:/Windows/System32/mdmpostprocessevaluator.dll",
		"C:/Windows/System32/mdmregistration.dll",
		"C:/Windows/System32/MdRes.exe",
		"C:/Windows/System32/MdSched.exe",
		"C:/Windows/System32/MediaFoundation.DefaultPerceptionProvider.dll",
		"C:/Windows/System32/MediaSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/MediaSystemToastIcon.png",
		"C:/Windows/System32/MediumRoom.bin",
		"C:/Windows/System32/MemoryDiagnostic.dll",
		"C:/Windows/System32/MessagingDataModel2.dll",
		"C:/Windows/System32/MessagingService.dll",
		"C:/Windows/System32/mf.dll",
		"C:/Windows/System32/mf3216.dll",
		"C:/Windows/System32/mfAACEnc.dll",
		"C:/Windows/System32/mfasfsrcsnk.dll",
		"C:/Windows/System32/mfaudiocnv.dll",
		"C:/Windows/System32/mfc100.dll",
		"C:/Windows/System32/mfc100chs.dll",
		"C:/Windows/System32/mfc100cht.dll",
		"C:/Windows/System32/mfc100deu.dll",
		"C:/Windows/System32/mfc100enu.dll",
		"C:/Windows/System32/mfc100esn.dll",
		"C:/Windows/System32/mfc100fra.dll",
		"C:/Windows/System32/mfc100ita.dll",
		"C:/Windows/System32/mfc100jpn.dll",
		"C:/Windows/System32/mfc100kor.dll",
		"C:/Windows/System32/mfc100rus.dll",
		"C:/Windows/System32/mfc100u.dll",
		"C:/Windows/System32/mfc110.dll",
		"C:/Windows/System32/mfc110chs.dll",
		"C:/Windows/System32/mfc110cht.dll",
		"C:/Windows/System32/mfc110deu.dll",
		"C:/Windows/System32/mfc110enu.dll",
		"C:/Windows/System32/mfc110esn.dll",
		"C:/Windows/System32/mfc110fra.dll",
		"C:/Windows/System32/mfc110ita.dll",
		"C:/Windows/System32/mfc110jpn.dll",
		"C:/Windows/System32/mfc110kor.dll",
		"C:/Windows/System32/mfc110rus.dll",
		"C:/Windows/System32/mfc110u.dll",
		"C:/Windows/System32/mfc120.dll",
		"C:/Windows/System32/mfc120chs.dll",
		"C:/Windows/System32/mfc120cht.dll",
		"C:/Windows/System32/mfc120deu.dll",
		"C:/Windows/System32/mfc120enu.dll",
		"C:/Windows/System32/mfc120esn.dll",
		"C:/Windows/System32/mfc120fra.dll",
		"C:/Windows/System32/mfc120ita.dll",
		"C:/Windows/System32/mfc120jpn.dll",
		"C:/Windows/System32/mfc120kor.dll",
		"C:/Windows/System32/mfc120rus.dll",
		"C:/Windows/System32/mfc120u.dll",
		"C:/Windows/System32/mfc140.dll",
		"C:/Windows/System32/mfc140chs.dll",
		"C:/Windows/System32/mfc140cht.dll",
		"C:/Windows/System32/mfc140d.dll",
		"C:/Windows/System32/mfc140deu.dll",
		"C:/Windows/System32/mfc140enu.dll",
		"C:/Windows/System32/mfc140esn.dll",
		"C:/Windows/System32/mfc140fra.dll",
		"C:/Windows/System32/mfc140ita.dll",
		"C:/Windows/System32/mfc140jpn.dll",
		"C:/Windows/System32/mfc140kor.dll",
		"C:/Windows/System32/mfc140rus.dll",
		"C:/Windows/System32/mfc140u.dll",
		"C:/Windows/System32/mfc140ud.dll",
		"C:/Windows/System32/mfc42.dll",
		"C:/Windows/System32/mfc42u.dll",
		"C:/Windows/System32/MFCaptureEngine.dll",
		"C:/Windows/System32/mfcm100.dll",
		"C:/Windows/System32/mfcm100u.dll",
		"C:/Windows/System32/mfcm110.dll",
		"C:/Windows/System32/mfcm110u.dll",
		"C:/Windows/System32/mfcm120.dll",
		"C:/Windows/System32/mfcm120u.dll",
		"C:/Windows/System32/mfcm140.dll",
		"C:/Windows/System32/mfcm140d.dll",
		"C:/Windows/System32/mfcm140u.dll",
		"C:/Windows/System32/mfcm140ud.dll",
		"C:/Windows/System32/mfcore.dll",
		"C:/Windows/System32/mfcsubs.dll",
		"C:/Windows/System32/mfds.dll",
		"C:/Windows/System32/mfdvdec.dll",
		"C:/Windows/System32/mferror.dll",
		"C:/Windows/System32/mfh263enc.dll",
		"C:/Windows/System32/mfh264enc.dll",
		"C:/Windows/System32/mfksproxy.dll",
		"C:/Windows/System32/MFMediaEngine.dll",
		"C:/Windows/System32/mfmjpegdec.dll",
		"C:/Windows/System32/mfmkvsrcsnk.dll",
		"C:/Windows/System32/mfmp4srcsnk.dll",
		"C:/Windows/System32/mfmpeg2srcsnk.dll",
		"C:/Windows/System32/mfnetcore.dll",
		"C:/Windows/System32/mfnetsrc.dll",
		"C:/Windows/System32/mfperfhelper.dll",
		"C:/Windows/System32/mfplat.dll",
		"C:/Windows/System32/MFPlay.dll",
		"C:/Windows/System32/mfpmp.exe",
		"C:/Windows/System32/mfps.dll",
		"C:/Windows/System32/mfreadwrite.dll",
		"C:/Windows/System32/mfsensorgroup.dll",
		"C:/Windows/System32/mfsrcsnk.dll",
		"C:/Windows/System32/mfsvr.dll",
		"C:/Windows/System32/mftranscode.dll",
		"C:/Windows/System32/mfvdsp.dll",
		"C:/Windows/System32/mfvfw.dll",
		"C:/Windows/System32/MFWMAAEC.DLL",
		"C:/Windows/System32/mfxplugin64_hw.dll",
		"C:/Windows/System32/mgmtapi.dll",
		"C:/Windows/System32/mgmtrefreshcredprov.dll",
		"C:/Windows/System32/mi.dll",
		"C:/Windows/System32/mibincodec.dll",
		"C:/Windows/System32/Microsoft",
		"C:/Windows/System32/Microsoft-Windows-AppModelExecEvents.dll",
		"C:/Windows/System32/microsoft-windows-battery-events.dll",
		"C:/Windows/System32/microsoft-windows-hal-events.dll",
		"C:/Windows/System32/Microsoft-Windows-Internal-Shell-NearShareExperience.dll",
		"C:/Windows/System32/microsoft-windows-kernel-pnp-events.dll",
		"C:/Windows/System32/microsoft-windows-kernel-power-events.dll",
		"C:/Windows/System32/microsoft-windows-kernel-processor-power-events.dll",
		"C:/Windows/System32/Microsoft-Windows-MapControls.dll",
		"C:/Windows/System32/Microsoft-Windows-MosHost.dll",
		"C:/Windows/System32/microsoft-windows-pdc.dll",
		"C:/Windows/System32/microsoft-windows-power-cad-events.dll",
		"C:/Windows/System32/microsoft-windows-processor-aggregator-events.dll",
		"C:/Windows/System32/microsoft-windows-sleepstudy-events.dll",
		"C:/Windows/System32/microsoft-windows-storage-tiering-events.dll",
		"C:/Windows/System32/microsoft-windows-system-events.dll",
		"C:/Windows/System32/Microsoft-WindowsPhone-SEManagementProvider.dll",
		"C:/Windows/System32/Microsoft.Bluetooth.Proxy.dll",
		"C:/Windows/System32/Microsoft.Bluetooth.Service.dll",
		"C:/Windows/System32/Microsoft.Bluetooth.UserService.dll",
		"C:/Windows/System32/Microsoft.Graphics.Display.DisplayEnhancementService.dll",
		"C:/Windows/System32/Microsoft.LocalUserImageProvider.dll",
		"C:/Windows/System32/Microsoft.Management.Infrastructure.Native.Unmanaged.dll",
		"C:/Windows/System32/Microsoft.Uev.AgentDriverEvents.dll",
		"C:/Windows/System32/Microsoft.Uev.AppAgent.dll",
		"C:/Windows/System32/Microsoft.Uev.CabUtil.dll",
		"C:/Windows/System32/Microsoft.Uev.CmUtil.dll",
		"C:/Windows/System32/Microsoft.Uev.Common.dll",
		"C:/Windows/System32/Microsoft.Uev.Common.WinRT.dll",
		"C:/Windows/System32/Microsoft.Uev.CommonBridge.dll",
		"C:/Windows/System32/Microsoft.Uev.ConfigWrapper.dll",
		"C:/Windows/System32/Microsoft.Uev.CscUnpinTool.exe",
		"C:/Windows/System32/Microsoft.Uev.EventLogMessages.dll",
		"C:/Windows/System32/Microsoft.Uev.LocalSyncProvider.dll",
		"C:/Windows/System32/Microsoft.Uev.ManagedEventLogging.dll",
		"C:/Windows/System32/Microsoft.Uev.Management.dll",
		"C:/Windows/System32/Microsoft.Uev.Management.WmiAccess.dll",
		"C:/Windows/System32/Microsoft.Uev.ModernAppAgent.dll",
		"C:/Windows/System32/Microsoft.Uev.ModernAppCore.dll",
		"C:/Windows/System32/Microsoft.Uev.ModernAppData.WinRT.dll",
		"C:/Windows/System32/Microsoft.Uev.ModernSync.dll",
		"C:/Windows/System32/Microsoft.Uev.MonitorSyncProvider.dll",
		"C:/Windows/System32/Microsoft.Uev.Office2010CustomActions.dll",
		"C:/Windows/System32/Microsoft.Uev.Office2013CustomActions.dll",
		"C:/Windows/System32/Microsoft.Uev.PrinterCustomActions.dll",
		"C:/Windows/System32/Microsoft.Uev.SmbSyncProvider.dll",
		"C:/Windows/System32/Microsoft.Uev.SyncCommon.dll",
		"C:/Windows/System32/Microsoft.Uev.SyncConditions.dll",
		"C:/Windows/System32/Microsoft.Uev.SyncController.exe",
		"C:/Windows/System32/Microsoft.Windows.DeploymentServices.ServerManager.Plugin.dll",
		"C:/Windows/System32/Microsoft.Windows.ServerManager.DhcpServer.Plugin.dll",
		"C:/Windows/System32/Microsoft.Windows.ServerManager.NetworkController.Plugin.dll",
		"C:/Windows/System32/Microsoft.Windows.ServerManager.NPASRole.Plugin.dll",
		"C:/Windows/System32/Microsoft.Windows.ServerManager.Plugins.Ipam.dll",
		"C:/Windows/System32/microsoft.windows.softwarelogo.showdesktop.exe",
		"C:/Windows/System32/MicrosoftAccount.TokenProvider.Core.dll",
		"C:/Windows/System32/MicrosoftAccountCloudAP.dll",
		"C:/Windows/System32/MicrosoftAccountExtension.dll",
		"C:/Windows/System32/MicrosoftAccountTokenProvider.dll",
		"C:/Windows/System32/MicrosoftAccountWAMExtension.dll",
		"C:/Windows/System32/MicrosoftEdgeBCHost.exe",
		"C:/Windows/System32/MicrosoftEdgeCP.exe",
		"C:/Windows/System32/MicrosoftEdgeDevTools.exe",
		"C:/Windows/System32/MicrosoftEdgeSH.exe",
		"C:/Windows/System32/midimap.dll",
		"C:/Windows/System32/migisol.dll",
		"C:/Windows/System32/migration",
		"C:/Windows/System32/miguiresource.dll",
		"C:/Windows/System32/migwiz",
		"C:/Windows/System32/mimefilt.dll",
		"C:/Windows/System32/mimofcodec.dll",
		"C:/Windows/System32/MinstoreEvents.dll",
		"C:/Windows/System32/MiracastInputMgr.dll",
		"C:/Windows/System32/MiracastReceiver.dll",
		"C:/Windows/System32/MiracastReceiverExt.dll",
		"C:/Windows/System32/MirrorDrvCompat.dll",
		"C:/Windows/System32/mispace.dll",
		"C:/Windows/System32/MissionControlAggregator.dll",
		"C:/Windows/System32/MissionControlAggregator_InventoryWrapper.dll",
		"C:/Windows/System32/MitigationClient.dll",
		"C:/Windows/System32/MitigationConfiguration.dll",
		"C:/Windows/System32/miutils.dll",
		"C:/Windows/System32/mlang.dat",
		"C:/Windows/System32/mlang.dll",
		"C:/Windows/System32/mmc.exe",
		"C:/Windows/System32/mmc.exe.config",
		"C:/Windows/System32/mmcbase.dll",
		"C:/Windows/System32/mmcndmgr.dll",
		"C:/Windows/System32/mmcshext.dll",
		"C:/Windows/System32/MMDevAPI.dll",
		"C:/Windows/System32/mmgaclient.dll",
		"C:/Windows/System32/mmgaproxystub.dll",
		"C:/Windows/System32/mmgaserver.exe",
		"C:/Windows/System32/mmres.dll",
		"C:/Windows/System32/mmsys.cpl",
		"C:/Windows/System32/mobilenetworking.dll",
		"C:/Windows/System32/mobsync.exe",
		"C:/Windows/System32/mode.com",
		"C:/Windows/System32/modemui.dll",
		"C:/Windows/System32/modernexecserver.dll",
		"C:/Windows/System32/more.com",
		"C:/Windows/System32/moricons.dll",
		"C:/Windows/System32/moshost.dll",
		"C:/Windows/System32/MosHostClient.dll",
		"C:/Windows/System32/moshostcore.dll",
		"C:/Windows/System32/MosStorage.dll",
		"C:/Windows/System32/mountvol.exe",
		"C:/Windows/System32/MouseSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/MouseSystemToastIcon.png",
		"C:/Windows/System32/MoUsoCoreWorker.exe",
		"C:/Windows/System32/MP3DMOD.DLL",
		"C:/Windows/System32/MP43DECD.DLL",
		"C:/Windows/System32/MP4SDECD.DLL",
		"C:/Windows/System32/Mpeg2Data.ax",
		"C:/Windows/System32/mpeval.dll",
		"C:/Windows/System32/mpg2splt.ax",
		"C:/Windows/System32/MPG4DECD.DLL",
		"C:/Windows/System32/mpnotify.exe",
		"C:/Windows/System32/mpr.dll",
		"C:/Windows/System32/mprapi.dll",
		"C:/Windows/System32/mprddm.dll",
		"C:/Windows/System32/mprdim.dll",
		"C:/Windows/System32/mprext.dll",
		"C:/Windows/System32/mprmsg.dll",
		"C:/Windows/System32/MpSigStub.exe",
		"C:/Windows/System32/MPSSVC.dll",
		"C:/Windows/System32/mpunits.dll",
		"C:/Windows/System32/MRINFO.EXE",
		"C:/Windows/System32/MrmCoreR.dll",
		"C:/Windows/System32/MrmDeploy.dll",
		"C:/Windows/System32/MrmIndexer.dll",
		"C:/Windows/System32/MRT",
		"C:/Windows/System32/MRT.exe",
		"C:/Windows/System32/mrt100.dll",
		"C:/Windows/System32/mrt_map.dll",
		"C:/Windows/System32/ms3dthumbnailprovider.dll",
		"C:/Windows/System32/msaatext.dll",
		"C:/Windows/System32/MSAC3ENC.DLL",
		"C:/Windows/System32/msacm32.dll",
		"C:/Windows/System32/msacm32.drv",
		"C:/Windows/System32/msadp32.acm",
		"C:/Windows/System32/msafd.dll",
		"C:/Windows/System32/MSAJApi.dll",
		"C:/Windows/System32/MSAlacDecoder.dll",
		"C:/Windows/System32/MSAlacEncoder.dll",
		"C:/Windows/System32/MSAMRNBDecoder.dll",
		"C:/Windows/System32/MSAMRNBEncoder.dll",
		"C:/Windows/System32/MSAMRNBSink.dll",
		"C:/Windows/System32/MSAMRNBSource.dll",
		"C:/Windows/System32/MSAProfileNotificationHandler.dll",
		"C:/Windows/System32/msasn1.dll",
		"C:/Windows/System32/MSAudDecMFT.dll",
		"C:/Windows/System32/msaudite.dll",
		"C:/Windows/System32/msauserext.dll",
		"C:/Windows/System32/mscandui.dll",
		"C:/Windows/System32/mscat32.dll",
		"C:/Windows/System32/MSchedExe.exe",
		"C:/Windows/System32/msclmd.dll",
		"C:/Windows/System32/mscms.dll",
		"C:/Windows/System32/msconfig.exe",
		"C:/Windows/System32/mscoree.dll",
		"C:/Windows/System32/mscorier.dll",
		"C:/Windows/System32/mscories.dll",
		"C:/Windows/System32/msctf.dll",
		"C:/Windows/System32/msctfime.ime",
		"C:/Windows/System32/MsCtfMonitor.dll",
		"C:/Windows/System32/msctfp.dll",
		"C:/Windows/System32/msctfui.dll",
		"C:/Windows/System32/msctfuimanager.dll",
		"C:/Windows/System32/msdadiag.dll",
		"C:/Windows/System32/msdart.dll",
		"C:/Windows/System32/msdatsrc.tlb",
		"C:/Windows/System32/msdelta.dll",
		"C:/Windows/System32/msdmo.dll",
		"C:/Windows/System32/MSDRM",
		"C:/Windows/System32/msdrm.dll",
		"C:/Windows/System32/msdt.exe",
		"C:/Windows/System32/MsDtc",
		"C:/Windows/System32/msdtc.exe",
		"C:/Windows/System32/msdtckrm.dll",
		"C:/Windows/System32/msdtclog.dll",
		"C:/Windows/System32/msdtcprx.dll",
		"C:/Windows/System32/msdtcspoffln.dll",
		"C:/Windows/System32/msdtctm.dll",
		"C:/Windows/System32/msdtcuiu.dll",
		"C:/Windows/System32/msdtcVSp1res.dll",
		"C:/Windows/System32/MSDvbNP.ax",
		"C:/Windows/System32/msdxm.ocx",
		"C:/Windows/System32/msdxm.tlb",
		"C:/Windows/System32/msfeeds.dll",
		"C:/Windows/System32/msfeedsbs.dll",
		"C:/Windows/System32/msfeedssync.exe",
		"C:/Windows/System32/MSFlacDecoder.dll",
		"C:/Windows/System32/MSFlacEncoder.dll",
		"C:/Windows/System32/msftedit.dll",
		"C:/Windows/System32/MsftOemDllIgneous.dll",
		"C:/Windows/System32/msg.exe",
		"C:/Windows/System32/msg711.acm",
		"C:/Windows/System32/msgsm32.acm",
		"C:/Windows/System32/MSHEIF.dll",
		"C:/Windows/System32/mshta.exe",
		"C:/Windows/System32/mshtml.dll",
		"C:/Windows/System32/mshtml.tlb",
		"C:/Windows/System32/MshtmlDac.dll",
		"C:/Windows/System32/mshtmled.dll",
		"C:/Windows/System32/mshtmler.dll",
		"C:/Windows/System32/msi.dll",
		"C:/Windows/System32/MsiCofire.dll",
		"C:/Windows/System32/msidcrl40.dll",
		"C:/Windows/System32/msident.dll",
		"C:/Windows/System32/msidle.dll",
		"C:/Windows/System32/msidntld.dll",
		"C:/Windows/System32/msieftp.dll",
		"C:/Windows/System32/msiexec.exe",
		"C:/Windows/System32/msihnd.dll",
		"C:/Windows/System32/msiltcfg.dll",
		"C:/Windows/System32/msimg32.dll",
		"C:/Windows/System32/msimsg.dll",
		"C:/Windows/System32/msimtf.dll",
		"C:/Windows/System32/msinfo32.exe",
		"C:/Windows/System32/msisip.dll",
		"C:/Windows/System32/msIso.dll",
		"C:/Windows/System32/msiwer.dll",
		"C:/Windows/System32/mskeyprotcli.dll",
		"C:/Windows/System32/mskeyprotect.dll",
		"C:/Windows/System32/msls31.dll",
		"C:/Windows/System32/msmpeg2adec.dll",
		"C:/Windows/System32/MSMPEG2ENC.DLL",
		"C:/Windows/System32/msmpeg2vdec.dll",
		"C:/Windows/System32/MSNP.ax",
		"C:/Windows/System32/msobjs.dll",
		"C:/Windows/System32/msoert2.dll",
		"C:/Windows/System32/MSOpusDecoder.dll",
		"C:/Windows/System32/mspaint.exe",
		"C:/Windows/System32/mspatcha.dll",
		"C:/Windows/System32/mspatchc.dll",
		"C:/Windows/System32/MSPhotography.dll",
		"C:/Windows/System32/msports.dll",
		"C:/Windows/System32/msprivs.dll",
		"C:/Windows/System32/msra.exe",
		"C:/Windows/System32/msrahc.dll",
		"C:/Windows/System32/MsraLegacy.tlb",
		"C:/Windows/System32/msrating.dll",
		"C:/Windows/System32/MSRAWImage.dll",
		"C:/Windows/System32/msrdc.dll",
		"C:/Windows/System32/MsRdpWebAccess.dll",
		"C:/Windows/System32/msrle32.dll",
		"C:/Windows/System32/msscntrs.dll",
		"C:/Windows/System32/mssecuser.dll",
		"C:/Windows/System32/mssecwfpu.dll",
		"C:/Windows/System32/mssign32.dll",
		"C:/Windows/System32/mssip32.dll",
		"C:/Windows/System32/mssitlb.dll",
		"C:/Windows/System32/MsSpellCheckingFacility.dll",
		"C:/Windows/System32/MsSpellCheckingHost.exe",
		"C:/Windows/System32/mssph.dll",
		"C:/Windows/System32/mssprxy.dll",
		"C:/Windows/System32/mssrch.dll",
		"C:/Windows/System32/mssvp.dll",
		"C:/Windows/System32/mstask.dll",
		"C:/Windows/System32/msTextPrediction.dll",
		"C:/Windows/System32/mstsc.exe",
		"C:/Windows/System32/mstscax.dll",
		"C:/Windows/System32/msutb.dll",
		"C:/Windows/System32/msv1_0.dll",
		"C:/Windows/System32/msvcirt.dll",
		"C:/Windows/System32/msvcp100.dll",
		"C:/Windows/System32/msvcp110.dll",
		"C:/Windows/System32/msvcp110_win.dll",
		"C:/Windows/System32/msvcp120.dll",
		"C:/Windows/System32/msvcp120_clr0400.dll",
		"C:/Windows/System32/msvcp140.dll",
		"C:/Windows/System32/msvcp140d.dll",
		"C:/Windows/System32/msvcp140d_atomic_wait.dll",
		"C:/Windows/System32/msvcp140d_codecvt_ids.dll",
		"C:/Windows/System32/msvcp140_1.dll",
		"C:/Windows/System32/msvcp140_1d.dll",
		"C:/Windows/System32/msvcp140_2.dll",
		"C:/Windows/System32/msvcp140_2d.dll",
		"C:/Windows/System32/msvcp140_atomic_wait.dll",
		"C:/Windows/System32/msvcp140_clr0400.dll",
		"C:/Windows/System32/msvcp140_codecvt_ids.dll",
		"C:/Windows/System32/msvcp60.dll",
		"C:/Windows/System32/msvcp_win.dll",
		"C:/Windows/System32/msvcr100.dll",
		"C:/Windows/System32/msvcr100_clr0400.dll",
		"C:/Windows/System32/msvcr110.dll",
		"C:/Windows/System32/msvcr120.dll",
		"C:/Windows/System32/msvcr120_clr0400.dll",
		"C:/Windows/System32/msvcrt.dll",
		"C:/Windows/System32/msvfw32.dll",
		"C:/Windows/System32/msvidc32.dll",
		"C:/Windows/System32/MSVidCtl.dll",
		"C:/Windows/System32/MSVideoDSP.dll",
		"C:/Windows/System32/MSVP9DEC.dll",
		"C:/Windows/System32/msvproc.dll",
		"C:/Windows/System32/MSVPXENC.dll",
		"C:/Windows/System32/MSWB7.dll",
		"C:/Windows/System32/MSWebp.dll",
		"C:/Windows/System32/mswmdm.dll",
		"C:/Windows/System32/mswsock.dll",
		"C:/Windows/System32/msxml3.dll",
		"C:/Windows/System32/msxml3r.dll",
		"C:/Windows/System32/msxml6.dll",
		"C:/Windows/System32/msxml6r.dll",
		"C:/Windows/System32/msyuv.dll",
		"C:/Windows/System32/MtcModel.dll",
		"C:/Windows/System32/mtedit.exe",
		"C:/Windows/System32/MTF.dll",
		"C:/Windows/System32/MTFAppServiceDS.dll",
		"C:/Windows/System32/MtfDecoder.dll",
		"C:/Windows/System32/MTFFuzzyDS.dll",
		"C:/Windows/System32/MTFServer.dll",
		"C:/Windows/System32/MTFSpellcheckDS.dll",
		"C:/Windows/System32/mtstocom.exe",
		"C:/Windows/System32/mtxclu.dll",
		"C:/Windows/System32/mtxdm.dll",
		"C:/Windows/System32/mtxex.dll",
		"C:/Windows/System32/mtxoci.dll",
		"C:/Windows/System32/MUI",
		"C:/Windows/System32/muifontsetup.dll",
		"C:/Windows/System32/MUILanguageCleanup.dll",
		"C:/Windows/System32/MuiUnattend.exe",
		"C:/Windows/System32/MultiDigiMon.exe",
		"C:/Windows/System32/musdialoghandlers.dll",
		"C:/Windows/System32/MusNotification.exe",
		"C:/Windows/System32/MusNotificationUx.exe",
		"C:/Windows/System32/MusNotifyIcon.exe",
		"C:/Windows/System32/MusUpdateHandlers.dll",
		"C:/Windows/System32/MuxInst.dll",
		"C:/Windows/System32/my-mm",
		"C:/Windows/System32/mycomput.dll",
		"C:/Windows/System32/mydocs.dll",
		"C:/Windows/System32/Mystify.scr",
		"C:/Windows/System32/NahimicAPO3ConfiguratorDaemonModule.dll",
		"C:/Windows/System32/NahimicAPO4.dll",
		"C:/Windows/System32/NahimicAPO4API.dll",
		"C:/Windows/System32/NahimicAPO4ConfiguratorDaemonModule.dll",
		"C:/Windows/System32/NahimicAPO4ExpertAPI.dll",
		"C:/Windows/System32/NahimicAPO4Volume.exe",
		"C:/Windows/System32/NahimicAPO4VolumeDaemonModule.dll",
		"C:/Windows/System32/NahimicPnPAPO4ConfiguratorDaemonModule.dll",
		"C:/Windows/System32/NahimicService.exe",
		"C:/Windows/System32/NahimicService.ini",
		"C:/Windows/System32/NahimicSharedMemory.dll",
		"C:/Windows/System32/NahimicSvc64.exe",
		"C:/Windows/System32/NAPCRYPT.DLL",
		"C:/Windows/System32/NapiNSP.dll",
		"C:/Windows/System32/Narrator.exe",
		"C:/Windows/System32/NarratorControlTemplates.xml",
		"C:/Windows/System32/NaturalAuth.dll",
		"C:/Windows/System32/NaturalAuthClient.dll",
		"C:/Windows/System32/NaturalLanguage6.dll",
		"C:/Windows/System32/navshutdown.dll",
		"C:/Windows/System32/nb-NO",
		"C:/Windows/System32/nbtstat.exe",
		"C:/Windows/System32/NcaApi.dll",
		"C:/Windows/System32/NcaSvc.dll",
		"C:/Windows/System32/ncbservice.dll",
		"C:/Windows/System32/NcdAutoSetup.dll",
		"C:/Windows/System32/NcdProp.dll",
		"C:/Windows/System32/nci.dll",
		"C:/Windows/System32/ncobjapi.dll",
		"C:/Windows/System32/ncpa.cpl",
		"C:/Windows/System32/ncrypt.dll",
		"C:/Windows/System32/ncryptprov.dll",
		"C:/Windows/System32/ncryptsslp.dll",
		"C:/Windows/System32/ncsi.dll",
		"C:/Windows/System32/ncuprov.dll",
		"C:/Windows/System32/ndadmin.exe",
		"C:/Windows/System32/nddeapi.dll",
		"C:/Windows/System32/NDF",
		"C:/Windows/System32/ndfapi.dll",
		"C:/Windows/System32/ndfetw.dll",
		"C:/Windows/System32/NdfEventView.xml",
		"C:/Windows/System32/ndfhcdiscovery.dll",
		"C:/Windows/System32/ndishc.dll",
		"C:/Windows/System32/NDKPing.exe",
		"C:/Windows/System32/ndproxystub.dll",
		"C:/Windows/System32/nduprov.dll",
		"C:/Windows/System32/negoexts.dll",
		"C:/Windows/System32/net.exe",
		"C:/Windows/System32/net1.exe",
		"C:/Windows/System32/netapi32.dll",
		"C:/Windows/System32/netbios.dll",
		"C:/Windows/System32/netbtugc.exe",
		"C:/Windows/System32/NetCellcoreCellManagerProviderResources.dll",
		"C:/Windows/System32/netcenter.dll",
		"C:/Windows/System32/netcfg.exe",
		"C:/Windows/System32/NetCfgNotifyObjectHost.exe",
		"C:/Windows/System32/netcfgx.dll",
		"C:/Windows/System32/netcorehc.dll",
		"C:/Windows/System32/netdiagfx.dll",
		"C:/Windows/System32/netdom.exe",
		"C:/Windows/System32/NetDriverInstall.dll",
		"C:/Windows/System32/netevent.dll",
		"C:/Windows/System32/NetEvtFwdr.exe",
		"C:/Windows/System32/netfxperf.dll",
		"C:/Windows/System32/neth.dll",
		"C:/Windows/System32/NetHost.exe",
		"C:/Windows/System32/netid.dll",
		"C:/Windows/System32/netiohlp.dll",
		"C:/Windows/System32/netiougc.exe",
		"C:/Windows/System32/netjoin.dll",
		"C:/Windows/System32/netlogon.dll",
		"C:/Windows/System32/netman.dll",
		"C:/Windows/System32/NetMgmtIF.dll",
		"C:/Windows/System32/netmsg.dll",
		"C:/Windows/System32/netplwiz.dll",
		"C:/Windows/System32/Netplwiz.exe",
		"C:/Windows/System32/netprofm.dll",
		"C:/Windows/System32/netprofmsvc.dll",
		"C:/Windows/System32/netprovfw.dll",
		"C:/Windows/System32/netprovisionsp.dll",
		"C:/Windows/System32/NetSetupApi.dll",
		"C:/Windows/System32/NetSetupEngine.dll",
		"C:/Windows/System32/NetSetupShim.dll",
		"C:/Windows/System32/NetSetupSvc.dll",
		"C:/Windows/System32/netsh.exe",
		"C:/Windows/System32/netshell.dll",
		"C:/Windows/System32/NETSTAT.EXE",
		"C:/Windows/System32/nettrace.dll",
		"C:/Windows/System32/NetTrace.PLA.Diagnostics.xml",
		"C:/Windows/System32/nettraceex.dll",
		"C:/Windows/System32/netutils.dll",
		"C:/Windows/System32/NetworkBindingEngineMigPlugin.dll",
		"C:/Windows/System32/NetworkCollectionAgent.dll",
		"C:/Windows/System32/NetworkDesktopSettings.dll",
		"C:/Windows/System32/networkexplorer.dll",
		"C:/Windows/System32/networkhelper.dll",
		"C:/Windows/System32/NetworkIcon.dll",
		"C:/Windows/System32/networkitemfactory.dll",
		"C:/Windows/System32/networklist",
		"C:/Windows/System32/NetworkMobileSettings.dll",
		"C:/Windows/System32/NetworkProxyCsp.dll",
		"C:/Windows/System32/NetworkQoSPolicyCSP.dll",
		"C:/Windows/System32/NetworkStatus.dll",
		"C:/Windows/System32/NetworkUXBroker.dll",
		"C:/Windows/System32/newdev.dll",
		"C:/Windows/System32/newdev.exe",
		"C:/Windows/System32/NFCProvisioningPlugin.dll",
		"C:/Windows/System32/NfcRadioMedia.dll",
		"C:/Windows/System32/ngccredprov.dll",
		"C:/Windows/System32/NgcCtnr.dll",
		"C:/Windows/System32/NgcCtnrGidsHandler.dll",
		"C:/Windows/System32/NgcCtnrSvc.dll",
		"C:/Windows/System32/NgcIso.exe",
		"C:/Windows/System32/NgcIsoCtnr.dll",
		"C:/Windows/System32/ngckeyenum.dll",
		"C:/Windows/System32/ngcksp.dll",
		"C:/Windows/System32/ngclocal.dll",
		"C:/Windows/System32/ngcpopkeysrv.dll",
		"C:/Windows/System32/NgcProCsp.dll",
		"C:/Windows/System32/ngcrecovery.dll",
		"C:/Windows/System32/ngcsvc.dll",
		"C:/Windows/System32/ngctasks.dll",
		"C:/Windows/System32/NhNotifSys.dll",
		"C:/Windows/System32/NhNotifSys.exe",
		"C:/Windows/System32/ninput.dll",
		"C:/Windows/System32/nl-NL",
		"C:/Windows/System32/nlaapi.dll",
		"C:/Windows/System32/nlahc.dll",
		"C:/Windows/System32/nlasvc.dll",
		"C:/Windows/System32/nlhtml.dll",
		"C:/Windows/System32/nlmgp.dll",
		"C:/Windows/System32/nlmproxy.dll",
		"C:/Windows/System32/nlmsprep.dll",
		"C:/Windows/System32/nlsbres.dll",
		"C:/Windows/System32/NlsData0000.dll",
		"C:/Windows/System32/NlsData0009.dll",
		"C:/Windows/System32/Nlsdl.dll",
		"C:/Windows/System32/NlsLexicons0009.dll",
		"C:/Windows/System32/nltest.exe",
		"C:/Windows/System32/NmaDirect.dll",
		"C:/Windows/System32/nmbind.exe",
		"C:/Windows/System32/nmscrub.exe",
		"C:/Windows/System32/NOISE.DAT",
		"C:/Windows/System32/normaliz.dll",
		"C:/Windows/System32/normidna.nls",
		"C:/Windows/System32/normnfc.nls",
		"C:/Windows/System32/normnfd.nls",
		"C:/Windows/System32/normnfkc.nls",
		"C:/Windows/System32/normnfkd.nls",
		"C:/Windows/System32/notepad.exe",
		"C:/Windows/System32/NotificationController.dll",
		"C:/Windows/System32/NotificationControllerPS.dll",
		"C:/Windows/System32/notificationplatformcomponent.dll",
		"C:/Windows/System32/npmproxy.dll",
		"C:/Windows/System32/NPSM.dll",
		"C:/Windows/System32/NPSMDesktopProvider.dll",
		"C:/Windows/System32/nrpsrv.dll",
		"C:/Windows/System32/nshhttp.dll",
		"C:/Windows/System32/nshipsec.dll",
		"C:/Windows/System32/nshwfp.dll",
		"C:/Windows/System32/nsi.dll",
		"C:/Windows/System32/nsisvc.dll",
		"C:/Windows/System32/nslookup.exe",
		"C:/Windows/System32/ntasn1.dll",
		"C:/Windows/System32/ntdll.dll",
		"C:/Windows/System32/ntdsapi.dll",
		"C:/Windows/System32/ntdsutil.exe",
		"C:/Windows/System32/ntfrsapi.dll",
		"C:/Windows/System32/ntlanman.dll",
		"C:/Windows/System32/ntlanui2.dll",
		"C:/Windows/System32/NtlmShared.dll",
		"C:/Windows/System32/ntmarta.dll",
		"C:/Windows/System32/ntoskrnl.exe",
		"C:/Windows/System32/ntprint.dll",
		"C:/Windows/System32/ntprint.exe",
		"C:/Windows/System32/ntshrui.dll",
		"C:/Windows/System32/ntvdm64.dll",
		"C:/Windows/System32/Nui",
		"C:/Windows/System32/NvAgent.dll",
		"C:/Windows/System32/nvspinfo.exe",
		"C:/Windows/System32/objsel.dll",
		"C:/Windows/System32/occache.dll",
		"C:/Windows/System32/OcpUpdateAgent.dll",
		"C:/Windows/System32/ocsetapi.dll",
		"C:/Windows/System32/odbc32.dll",
		"C:/Windows/System32/odbcad32.exe",
		"C:/Windows/System32/odbcbcp.dll",
		"C:/Windows/System32/odbcconf.dll",
		"C:/Windows/System32/odbcconf.exe",
		"C:/Windows/System32/odbcconf.rsp",
		"C:/Windows/System32/odbccp32.dll",
		"C:/Windows/System32/odbccr32.dll",
		"C:/Windows/System32/odbccu32.dll",
		"C:/Windows/System32/odbcint.dll",
		"C:/Windows/System32/odbctrac.dll",
		"C:/Windows/System32/OEMDefaultAssociations.dll",
		"C:/Windows/System32/OEMDefaultAssociations.xml",
		"C:/Windows/System32/oemlicense.dll",
		"C:/Windows/System32/ofdeploy.exe",
		"C:/Windows/System32/offfilt.dll",
		"C:/Windows/System32/officecsp.dll",
		"C:/Windows/System32/offlinelsa.dll",
		"C:/Windows/System32/offlinesam.dll",
		"C:/Windows/System32/offreg.dll",
		"C:/Windows/System32/oflc-nz.rs",
		"C:/Windows/System32/OkDone_80.contrast-black.png",
		"C:/Windows/System32/OkDone_80.contrast-white.png",
		"C:/Windows/System32/OkDone_80.png",
		"C:/Windows/System32/ole32.dll",
		"C:/Windows/System32/oleacc.dll",
		"C:/Windows/System32/oleacchooks.dll",
		"C:/Windows/System32/oleaccrc.dll",
		"C:/Windows/System32/oleaut32.dll",
		"C:/Windows/System32/oledlg.dll",
		"C:/Windows/System32/oleprn.dll",
		"C:/Windows/System32/OmaDmAgent.dll",
		"C:/Windows/System32/omadmapi.dll",
		"C:/Windows/System32/omadmclient.exe",
		"C:/Windows/System32/omadmprc.exe",
		"C:/Windows/System32/OnDemandBrokerClient.dll",
		"C:/Windows/System32/OnDemandConnRouteHelper.dll",
		"C:/Windows/System32/OneBackupHandler.dll",
		"C:/Windows/System32/OneCoreCommonProxyStub.dll",
		"C:/Windows/System32/OneCoreUAPCommonProxyStub.dll",
		"C:/Windows/System32/OneDriveSettingSyncProvider.dll",
		"C:/Windows/System32/OneSettingsClient.dll",
		"C:/Windows/System32/onex.dll",
		"C:/Windows/System32/onexui.dll",
		"C:/Windows/System32/onnxruntime.dll",
		"C:/Windows/System32/oobe",
		"C:/Windows/System32/OOBE-Maintenance.exe",
		"C:/Windows/System32/OpcServices.dll",
		"C:/Windows/System32/OpenCL.dll",
		"C:/Windows/System32/openfiles.exe",
		"C:/Windows/System32/opengl32.dll",
		"C:/Windows/System32/OpenSSH",
		"C:/Windows/System32/OpenWith.exe",
		"C:/Windows/System32/OptionalFeatures.exe",
		"C:/Windows/System32/ortcengine.dll",
		"C:/Windows/System32/osa-Osge-001",
		"C:/Windows/System32/osbaseln.dll",
		"C:/Windows/System32/osk.exe",
		"C:/Windows/System32/OskSupport.dll",
		"C:/Windows/System32/osuninst.dll",
		"C:/Windows/System32/OutdoorAudioEnvironment.bin",
		"C:/Windows/System32/P2P.dll",
		"C:/Windows/System32/P2PGraph.dll",
		"C:/Windows/System32/p2pnetsh.dll",
		"C:/Windows/System32/p2psvc.dll",
		"C:/Windows/System32/p9np.dll",
		"C:/Windows/System32/pacjsworker.exe",
		"C:/Windows/System32/PackagedCWALauncher.exe",
		"C:/Windows/System32/PackageInspector.exe",
		"C:/Windows/System32/packager.dll",
		"C:/Windows/System32/PackageStateChangeHandler.dll",
		"C:/Windows/System32/PackageStateRoaming.dll",
		"C:/Windows/System32/panmap.dll",
		"C:/Windows/System32/PasswordEnrollmentManager.dll",
		"C:/Windows/System32/PasswordOnWakeSettingFlyout.exe",
		"C:/Windows/System32/PATHPING.EXE",
		"C:/Windows/System32/pautoenr.dll",
		"C:/Windows/System32/PayloadRestrictions.dll",
		"C:/Windows/System32/PaymentMediatorServiceProxy.dll",
		"C:/Windows/System32/pcacli.dll",
		"C:/Windows/System32/pcadm.dll",
		"C:/Windows/System32/pcaevts.dll",
		"C:/Windows/System32/pcalua.exe",
		"C:/Windows/System32/pcasvc.dll",
		"C:/Windows/System32/pcaui.dll",
		"C:/Windows/System32/pcaui.exe",
		"C:/Windows/System32/pcbp.rs",
		"C:/Windows/System32/pcl.sep",
		"C:/Windows/System32/PCPKsp.dll",
		"C:/Windows/System32/pcrpf.dll",
		"C:/Windows/System32/PCShellCommonProxyStub.dll",
		"C:/Windows/System32/pcsvDevice.dll",
		"C:/Windows/System32/pcwrun.exe",
		"C:/Windows/System32/pcwum.dll",
		"C:/Windows/System32/pcwutl.dll",
		"C:/Windows/System32/pdh.dll",
		"C:/Windows/System32/pdhui.dll",
		"C:/Windows/System32/PeerDist.dll",
		"C:/Windows/System32/PeerDistAD.dll",
		"C:/Windows/System32/PeerDistCacheProvider.dll",
		"C:/Windows/System32/PeerDistCleaner.dll",
		"C:/Windows/System32/PeerDistHttpTrans.dll",
		"C:/Windows/System32/PeerDistSh.dll",
		"C:/Windows/System32/PeerDistSvc.dll",
		"C:/Windows/System32/PeerDistWSDDiscoProv.dll",
		"C:/Windows/System32/pegi-pt.rs",
		"C:/Windows/System32/pegi.rs",
		"C:/Windows/System32/PeopleAPIs.dll",
		"C:/Windows/System32/PeopleBand.dll",
		"C:/Windows/System32/PerceptionDevice.dll",
		"C:/Windows/System32/PerceptionSimulation",
		"C:/Windows/System32/PerceptionSimulation.ProxyStubs.dll",
		"C:/Windows/System32/PerceptionSimulationExtensions.dll",
		"C:/Windows/System32/PerceptionSimulationManager.dll",
		"C:/Windows/System32/perfc009.dat",
		"C:/Windows/System32/perfctrs.dll",
		"C:/Windows/System32/perfd009.dat",
		"C:/Windows/System32/perfdisk.dll",
		"C:/Windows/System32/perfh009.dat",
		"C:/Windows/System32/perfi009.dat",
		"C:/Windows/System32/perfmon.exe",
		"C:/Windows/System32/perfmon.msc",
		"C:/Windows/System32/perfnet.dll",
		"C:/Windows/System32/perfos.dll",
		"C:/Windows/System32/perfproc.dll",
		"C:/Windows/System32/PerfStringBackup.INI",
		"C:/Windows/System32/perftrack.dll",
		"C:/Windows/System32/perfts.dll",
		"C:/Windows/System32/PersonalizationCSP.dll",
		"C:/Windows/System32/phoneactivate.exe",
		"C:/Windows/System32/PhoneCallHistoryApis.dll",
		"C:/Windows/System32/PhoneOm.dll",
		"C:/Windows/System32/PhonePlatformAbstraction.dll",
		"C:/Windows/System32/PhoneProviders.dll",
		"C:/Windows/System32/PhoneService.dll",
		"C:/Windows/System32/PhoneServiceRes.dll",
		"C:/Windows/System32/PhoneSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/PhoneSystemToastIcon.png",
		"C:/Windows/System32/Phoneutil.dll",
		"C:/Windows/System32/PhoneutilRes.dll",
		"C:/Windows/System32/PhotoMetadataHandler.dll",
		"C:/Windows/System32/PhotoScreensaver.scr",
		"C:/Windows/System32/photowiz.dll",
		"C:/Windows/System32/PickerHost.exe",
		"C:/Windows/System32/PickerPlatform.dll",
		"C:/Windows/System32/pid.dll",
		"C:/Windows/System32/pidgenx.dll",
		"C:/Windows/System32/pifmgr.dll",
		"C:/Windows/System32/PimIndexMaintenance.dll",
		"C:/Windows/System32/PimIndexMaintenanceClient.dll",
		"C:/Windows/System32/Pimstore.dll",
		"C:/Windows/System32/PinEnrollmentBroker.exe",
		"C:/Windows/System32/PinEnrollmentHelper.dll",
		"C:/Windows/System32/PING.EXE",
		"C:/Windows/System32/pkeyhelper.dll",
		"C:/Windows/System32/PkgMgr.exe",
		"C:/Windows/System32/PktMon.exe",
		"C:/Windows/System32/PktMonApi.dll",
		"C:/Windows/System32/pku2u.dll",
		"C:/Windows/System32/pl-PL",
		"C:/Windows/System32/pla.dll",
		"C:/Windows/System32/plasrv.exe",
		"C:/Windows/System32/playlistfolder.dll",
		"C:/Windows/System32/PlaySndSrv.dll",
		"C:/Windows/System32/PlayToDevice.dll",
		"C:/Windows/System32/PlayToManager.dll",
		"C:/Windows/System32/playtomenu.dll",
		"C:/Windows/System32/PlayToReceiver.dll",
		"C:/Windows/System32/PlayToStatusProvider.dll",
		"C:/Windows/System32/ploptin.dll",
		"C:/Windows/System32/pmcsnap.dll",
		"C:/Windows/System32/pngfilt.dll",
		"C:/Windows/System32/pnidui.dll",
		"C:/Windows/System32/pnpclean.dll",
		"C:/Windows/System32/pnppolicy.dll",
		"C:/Windows/System32/pnpts.dll",
		"C:/Windows/System32/pnpui.dll",
		"C:/Windows/System32/PnPUnattend.exe",
		"C:/Windows/System32/pnputil.exe",
		"C:/Windows/System32/PNPXAssoc.dll",
		"C:/Windows/System32/PNPXAssocPrx.dll",
		"C:/Windows/System32/pnrpauto.dll",
		"C:/Windows/System32/Pnrphc.dll",
		"C:/Windows/System32/pnrpnsp.dll",
		"C:/Windows/System32/pnrpsvc.dll",
		"C:/Windows/System32/PointOfService",
		"C:/Windows/System32/policymanager.dll",
		"C:/Windows/System32/policymanagerprecheck.dll",
		"C:/Windows/System32/polstore.dll",
		"C:/Windows/System32/poqexec.exe",
		"C:/Windows/System32/PortableDeviceApi.dll",
		"C:/Windows/System32/PortableDeviceClassExtension.dll",
		"C:/Windows/System32/PortableDeviceConnectApi.dll",
		"C:/Windows/System32/PortableDeviceStatus.dll",
		"C:/Windows/System32/PortableDeviceSyncProvider.dll",
		"C:/Windows/System32/PortableDeviceTypes.dll",
		"C:/Windows/System32/PortableDeviceWiaCompat.dll",
		"C:/Windows/System32/posetup.dll",
		"C:/Windows/System32/pospaymentsworker.exe",
		"C:/Windows/System32/POSyncServices.dll",
		"C:/Windows/System32/pots.dll",
		"C:/Windows/System32/powercfg.cpl",
		"C:/Windows/System32/powercfg.exe",
		"C:/Windows/System32/powercpl.dll",
		"C:/Windows/System32/powrprof.dll",
		"C:/Windows/System32/ppcsnap.dll",
		"C:/Windows/System32/prauthproviders.dll",
		"C:/Windows/System32/PresentationCFFRasterizerNative_v0300.dll",
		"C:/Windows/System32/PresentationHost.exe",
		"C:/Windows/System32/PresentationHostProxy.dll",
		"C:/Windows/System32/PresentationNative_v0300.dll",
		"C:/Windows/System32/PresentationSettings.exe",
		"C:/Windows/System32/prevhost.exe",
		"C:/Windows/System32/prflbmsg.dll",
		"C:/Windows/System32/print.exe",
		"C:/Windows/System32/Print.PrintSupport.Source.dll",
		"C:/Windows/System32/Print.Workflow.Source.dll",
		"C:/Windows/System32/PrintBrmUi.exe",
		"C:/Windows/System32/PrinterCleanupTask.dll",
		"C:/Windows/System32/printfilterpipelineprxy.dll",
		"C:/Windows/System32/printfilterpipelinesvc.exe",
		"C:/Windows/System32/Printing_Admin_Scripts",
		"C:/Windows/System32/PrintIsolationHost.exe",
		"C:/Windows/System32/PrintIsolationProxy.dll",
		"C:/Windows/System32/printmanagement.msc",
		"C:/Windows/System32/PrintPlatformConfig.dll",
		"C:/Windows/System32/PrintRenderAPIHost.DLL",
		"C:/Windows/System32/printticketvalidation.dll",
		"C:/Windows/System32/printui.dll",
		"C:/Windows/System32/printui.exe",
		"C:/Windows/System32/PrintWorkflowService.dll",
		"C:/Windows/System32/PrintWSDAHost.dll",
		"C:/Windows/System32/prm0009.dll",
		"C:/Windows/System32/prncache.dll",
		"C:/Windows/System32/prnfldr.dll",
		"C:/Windows/System32/prnntfy.dll",
		"C:/Windows/System32/prntvpt.dll",
		"C:/Windows/System32/ProductEnumerator.dll",
		"C:/Windows/System32/profapi.dll",
		"C:/Windows/System32/profext.dll",
		"C:/Windows/System32/profprov.dll",
		"C:/Windows/System32/profsvc.dll",
		"C:/Windows/System32/profsvcext.dll",
		"C:/Windows/System32/propshts.dll",
		"C:/Windows/System32/propsys.dll",
		"C:/Windows/System32/proquota.exe",
		"C:/Windows/System32/provcore.dll",
		"C:/Windows/System32/provdatastore.dll",
		"C:/Windows/System32/provdiagnostics.dll",
		"C:/Windows/System32/provengine.dll",
		"C:/Windows/System32/provhandlers.dll",
		"C:/Windows/System32/provisioningcommandscsp.dll",
		"C:/Windows/System32/provisioningcsp.dll",
		"C:/Windows/System32/ProvisioningHandlers.dll",
		"C:/Windows/System32/provlaunch.exe",
		"C:/Windows/System32/provmigrate.dll",
		"C:/Windows/System32/provops.dll",
		"C:/Windows/System32/provpackageapidll.dll",
		"C:/Windows/System32/provplatformdesktop.dll",
		"C:/Windows/System32/ProvPluginEng.dll",
		"C:/Windows/System32/provsvc.dll",
		"C:/Windows/System32/ProvSysprep.dll",
		"C:/Windows/System32/provthrd.dll",
		"C:/Windows/System32/provtool.exe",
		"C:/Windows/System32/ProximityCommon.dll",
		"C:/Windows/System32/ProximityCommonPal.dll",
		"C:/Windows/System32/ProximityRtapiPal.dll",
		"C:/Windows/System32/ProximityService.dll",
		"C:/Windows/System32/ProximityServicePal.dll",
		"C:/Windows/System32/ProximityToast",
		"C:/Windows/System32/ProximityUxHost.exe",
		"C:/Windows/System32/prproc.exe",
		"C:/Windows/System32/prvdmofcomp.dll",
		"C:/Windows/System32/psapi.dll",
		"C:/Windows/System32/pscript.sep",
		"C:/Windows/System32/PSHED.DLL",
		"C:/Windows/System32/psisdecd.dll",
		"C:/Windows/System32/psisrndr.ax",
		"C:/Windows/System32/PSModuleDiscoveryProvider.dll",
		"C:/Windows/System32/psmodulediscoveryprovider.mof",
		"C:/Windows/System32/PsmServiceExtHost.dll",
		"C:/Windows/System32/psmsrv.dll",
		"C:/Windows/System32/psr.exe",
		"C:/Windows/System32/pstask.dll",
		"C:/Windows/System32/pstorec.dll",
		"C:/Windows/System32/pt-BR",
		"C:/Windows/System32/pt-PT",
		"C:/Windows/System32/ptpprov.dll",
		"C:/Windows/System32/puiapi.dll",
		"C:/Windows/System32/puiobj.dll",
		"C:/Windows/System32/PushToInstall.dll",
		"C:/Windows/System32/pwlauncher.dll",
		"C:/Windows/System32/pwlauncher.exe",
		"C:/Windows/System32/pwrshplugin.dll",
		"C:/Windows/System32/pwsso.dll",
		"C:/Windows/System32/qappsrv.exe",
		"C:/Windows/System32/qasf.dll",
		"C:/Windows/System32/qcap.dll",
		"C:/Windows/System32/qdv.dll",
		"C:/Windows/System32/qdvd.dll",
		"C:/Windows/System32/qedit.dll",
		"C:/Windows/System32/qedwipes.dll",
		"C:/Windows/System32/qmgr.dll",
		"C:/Windows/System32/qprocess.exe",
		"C:/Windows/System32/quartz.dll",
		"C:/Windows/System32/Query.dll",
		"C:/Windows/System32/query.exe",
		"C:/Windows/System32/QuickActionsDataModel.dll",
		"C:/Windows/System32/quickassist.exe",
		"C:/Windows/System32/QuietHours.dll",
		"C:/Windows/System32/quser.exe",
		"C:/Windows/System32/qwave.dll",
		"C:/Windows/System32/qwinsta.exe",
		"C:/Windows/System32/RacEngn.dll",
		"C:/Windows/System32/racpldlg.dll",
		"C:/Windows/System32/radardt.dll",
		"C:/Windows/System32/radarrs.dll",
		"C:/Windows/System32/RADCUI.dll",
		"C:/Windows/System32/ras",
		"C:/Windows/System32/rasadhlp.dll",
		"C:/Windows/System32/rasapi32.dll",
		"C:/Windows/System32/rasauto.dll",
		"C:/Windows/System32/rasautou.exe",
		"C:/Windows/System32/raschap.dll",
		"C:/Windows/System32/raschapext.dll",
		"C:/Windows/System32/rasctrnm.h",
		"C:/Windows/System32/rasctrs.dll",
		"C:/Windows/System32/rascustom.dll",
		"C:/Windows/System32/rasdiag.dll",
		"C:/Windows/System32/rasdial.exe",
		"C:/Windows/System32/rasdlg.dll",
		"C:/Windows/System32/raserver.exe",
		"C:/Windows/System32/rasgcw.dll",
		"C:/Windows/System32/rasman.dll",
		"C:/Windows/System32/rasmans.dll",
		"C:/Windows/System32/rasmbmgr.dll",
		"C:/Windows/System32/RasMediaManager.dll",
		"C:/Windows/System32/RASMM.dll",
		"C:/Windows/System32/rasmontr.dll",
		"C:/Windows/System32/rasphone.exe",
		"C:/Windows/System32/rasplap.dll",
		"C:/Windows/System32/rasppp.dll",
		"C:/Windows/System32/rastapi.dll",
		"C:/Windows/System32/rastls.dll",
		"C:/Windows/System32/rastlsext.dll",
		"C:/Windows/System32/RasToast",
		"C:/Windows/System32/rdbui.dll",
		"C:/Windows/System32/RdmsInst.dll",
		"C:/Windows/System32/rdmsres.dll",
		"C:/Windows/System32/rdp4vs.dll",
		"C:/Windows/System32/rdpbase.dll",
		"C:/Windows/System32/rdpcfgex.dll",
		"C:/Windows/System32/rdpclip.exe",
		"C:/Windows/System32/rdpcore.dll",
		"C:/Windows/System32/rdpcorets.dll",
		"C:/Windows/System32/rdpcredentialprovider.dll",
		"C:/Windows/System32/rdpencom.dll",
		"C:/Windows/System32/rdpendp.dll",
		"C:/Windows/System32/rdpinit.exe",
		"C:/Windows/System32/rdpinput.exe",
		"C:/Windows/System32/rdpnano.dll",
		"C:/Windows/System32/RdpRelayTransport.dll",
		"C:/Windows/System32/RdpSa.exe",
		"C:/Windows/System32/RdpSaProxy.exe",
		"C:/Windows/System32/RdpSaPs.dll",
		"C:/Windows/System32/RdpSaUacHelper.exe",
		"C:/Windows/System32/rdpserverbase.dll",
		"C:/Windows/System32/rdpsharercom.dll",
		"C:/Windows/System32/rdpshell.exe",
		"C:/Windows/System32/rdpsign.exe",
		"C:/Windows/System32/rdpudd.dll",
		"C:/Windows/System32/rdpviewerax.dll",
		"C:/Windows/System32/rdrleakdiag.exe",
		"C:/Windows/System32/RDSAppXHelper.dll",
		"C:/Windows/System32/rdsdwmdr.dll",
		"C:/Windows/System32/rdsxvmaudio.dll",
		"C:/Windows/System32/rdvvmtransport.dll",
		"C:/Windows/System32/RDXService.dll",
		"C:/Windows/System32/RDXTaskFactory.dll",
		"C:/Windows/System32/readCloudDataSettings.exe",
		"C:/Windows/System32/ReAgent.dll",
		"C:/Windows/System32/ReAgentc.exe",
		"C:/Windows/System32/ReAgentTask.dll",
		"C:/Windows/System32/recdisc.exe",
		"C:/Windows/System32/recover.exe",
		"C:/Windows/System32/Recovery",
		"C:/Windows/System32/recovery.dll",
		"C:/Windows/System32/RecoveryDrive.exe",
		"C:/Windows/System32/redircmp.exe",
		"C:/Windows/System32/redirusr.exe",
		"C:/Windows/System32/refsutil.exe",
		"C:/Windows/System32/reg.exe",
		"C:/Windows/System32/regapi.dll",
		"C:/Windows/System32/RegCtrl.dll",
		"C:/Windows/System32/regedt32.exe",
		"C:/Windows/System32/regidle.dll",
		"C:/Windows/System32/regini.exe",
		"C:/Windows/System32/Register-CimProvider.exe",
		"C:/Windows/System32/regsvc.dll",
		"C:/Windows/System32/regsvr32.exe",
		"C:/Windows/System32/reguwpapi.dll",
		"C:/Windows/System32/ReInfo.dll",
		"C:/Windows/System32/rekeywiz.exe",
		"C:/Windows/System32/relog.exe",
		"C:/Windows/System32/RelPost.exe",
		"C:/Windows/System32/RemoteAppLifetimeManager.exe",
		"C:/Windows/System32/RemoteAppLifetimeManagerProxyStub.dll",
		"C:/Windows/System32/remoteaudioendpoint.dll",
		"C:/Windows/System32/RemoteFileBrowse.dll",
		"C:/Windows/System32/remotepg.dll",
		"C:/Windows/System32/RemotePosWorker.exe",
		"C:/Windows/System32/remotesp.tsp",
		"C:/Windows/System32/RemoteSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/RemoteSystemToastIcon.png",
		"C:/Windows/System32/RemoteWipeCSP.dll",
		"C:/Windows/System32/RemovableMediaProvisioningPlugin.dll",
		"C:/Windows/System32/RemoveDeviceContextHandler.dll",
		"C:/Windows/System32/RemoveDeviceElevated.dll",
		"C:/Windows/System32/removerootporterr.mof",
		"C:/Windows/System32/rendezvousSession.tlb",
		"C:/Windows/System32/rendom.exe",
		"C:/Windows/System32/repadmin.exe",
		"C:/Windows/System32/repair-bde.exe",
		"C:/Windows/System32/replace.exe",
		"C:/Windows/System32/ReportingCSP.dll",
		"C:/Windows/System32/RESAMPLEDMO.DLL",
		"C:/Windows/System32/ResBParser.dll",
		"C:/Windows/System32/reset.exe",
		"C:/Windows/System32/reseteng.dll",
		"C:/Windows/System32/ResetEngine.dll",
		"C:/Windows/System32/ResetEngine.exe",
		"C:/Windows/System32/ResetEngOnline.dll",
		"C:/Windows/System32/resmon.exe",
		"C:/Windows/System32/ResourceMapper.dll",
		"C:/Windows/System32/ResourcePolicyClient.dll",
		"C:/Windows/System32/ResourcePolicyServer.dll",
		"C:/Windows/System32/ResPriHMImageList",
		"C:/Windows/System32/ResPriHMImageListLowCost",
		"C:/Windows/System32/ResPriImageList",
		"C:/Windows/System32/ResPriImageListLowCost",
		"C:/Windows/System32/RestartManager.mof",
		"C:/Windows/System32/RestartManagerUninstall.mof",
		"C:/Windows/System32/RestartNowPower_80.contrast-black.png",
		"C:/Windows/System32/RestartNowPower_80.contrast-white.png",
		"C:/Windows/System32/RestartNowPower_80.png",
		"C:/Windows/System32/RestartTonight_80.png",
		"C:/Windows/System32/RestartTonight_80_contrast-black.png",
		"C:/Windows/System32/RestartTonight_80_contrast-white.png",
		"C:/Windows/System32/restore",
		"C:/Windows/System32/resutils.dll",
		"C:/Windows/System32/rgb9rast.dll",
		"C:/Windows/System32/rgnupdt.exe",
		"C:/Windows/System32/Ribbons.scr",
		"C:/Windows/System32/riched20.dll",
		"C:/Windows/System32/riched32.dll",
		"C:/Windows/System32/rilproxy.dll",
		"C:/Windows/System32/RjvMDMConfig.dll",
		"C:/Windows/System32/RMActivate.exe",
		"C:/Windows/System32/RMActivate_isv.exe",
		"C:/Windows/System32/RMActivate_ssp.exe",
		"C:/Windows/System32/RMActivate_ssp_isv.exe",
		"C:/Windows/System32/RMapi.dll",
		"C:/Windows/System32/rmclient.dll",
		"C:/Windows/System32/RmClient.exe",
		"C:/Windows/System32/RMSRoamingSecurity.dll",
		"C:/Windows/System32/rmttpmvscmgrsvr.exe",
		"C:/Windows/System32/rnr20.dll",
		"C:/Windows/System32/ro-RO",
		"C:/Windows/System32/RoamingSecurity.dll",
		"C:/Windows/System32/Robocopy.exe",
		"C:/Windows/System32/rometadata.dll",
		"C:/Windows/System32/rootporterr.mof",
		"C:/Windows/System32/RotMgr.dll",
		"C:/Windows/System32/ROUTE.EXE",
		"C:/Windows/System32/RpcEpMap.dll",
		"C:/Windows/System32/rpchttp.dll",
		"C:/Windows/System32/RpcNs4.dll",
		"C:/Windows/System32/rpcnsh.dll",
		"C:/Windows/System32/RpcPing.exe",
		"C:/Windows/System32/rpcrt4.dll",
		"C:/Windows/System32/RpcRtRemote.dll",
		"C:/Windows/System32/rpcss.dll",
		"C:/Windows/System32/rrinstaller.exe",
		"C:/Windows/System32/rsaenh.dll",
		"C:/Windows/System32/rshx32.dll",
		"C:/Windows/System32/rsop.msc",
		"C:/Windows/System32/RstMwEventLogMsg.dll",
		"C:/Windows/System32/RstrtMgr.dll",
		"C:/Windows/System32/rstrui.exe",
		"C:/Windows/System32/rtffilt.dll",
		"C:/Windows/System32/rtm.dll",
		"C:/Windows/System32/rtmcodecs.dll",
		"C:/Windows/System32/RTMediaFrame.dll",
		"C:/Windows/System32/rtmmvrortc.dll",
		"C:/Windows/System32/rtmpal.dll",
		"C:/Windows/System32/rtmpltfm.dll",
		"C:/Windows/System32/rtutils.dll",
		"C:/Windows/System32/RTWorkQ.dll",
		"C:/Windows/System32/ru-RU",
		"C:/Windows/System32/RuleBasedDS.dll",
		"C:/Windows/System32/runas.exe",
		"C:/Windows/System32/rundll32.exe",
		"C:/Windows/System32/runexehelper.exe",
		"C:/Windows/System32/RunLegacyCPLElevated.exe",
		"C:/Windows/System32/runonce.exe",
		"C:/Windows/System32/RuntimeBroker.exe",
		"C:/Windows/System32/rwinsta.exe",
		"C:/Windows/System32/samcli.dll",
		"C:/Windows/System32/samlib.dll",
		"C:/Windows/System32/samsrv.dll",
		"C:/Windows/System32/sas.dll",
		"C:/Windows/System32/sbe.dll",
		"C:/Windows/System32/sbeio.dll",
		"C:/Windows/System32/sberes.dll",
		"C:/Windows/System32/sbresources.dll",
		"C:/Windows/System32/sbservicetrigger.dll",
		"C:/Windows/System32/sc.exe",
		"C:/Windows/System32/ScanPlugin.dll",
		"C:/Windows/System32/scansetting.dll",
		"C:/Windows/System32/SCardBi.dll",
		"C:/Windows/System32/SCardDlg.dll",
		"C:/Windows/System32/SCardSvr.dll",
		"C:/Windows/System32/ScavengeSpace.xml",
		"C:/Windows/System32/scavengeui.dll",
		"C:/Windows/System32/ScDeviceEnum.dll",
		"C:/Windows/System32/scecli.dll",
		"C:/Windows/System32/scesrv.dll",
		"C:/Windows/System32/schannel.dll",
		"C:/Windows/System32/schedcli.dll",
		"C:/Windows/System32/schedsvc.dll",
		"C:/Windows/System32/ScheduleTime_80.contrast-black.png",
		"C:/Windows/System32/ScheduleTime_80.contrast-white.png",
		"C:/Windows/System32/ScheduleTime_80.png",
		"C:/Windows/System32/schmmgmt.dll",
		"C:/Windows/System32/schtasks.exe",
		"C:/Windows/System32/scksp.dll",
		"C:/Windows/System32/scripto.dll",
		"C:/Windows/System32/ScriptRunner.exe",
		"C:/Windows/System32/scrnsave.scr",
		"C:/Windows/System32/scrobj.dll",
		"C:/Windows/System32/scrptadm.dll",
		"C:/Windows/System32/scrrun.dll",
		"C:/Windows/System32/sdbinst.exe",
		"C:/Windows/System32/sdchange.exe",
		"C:/Windows/System32/sdclt.exe",
		"C:/Windows/System32/sdcpl.dll",
		"C:/Windows/System32/SDDS.dll",
		"C:/Windows/System32/sdengin2.dll",
		"C:/Windows/System32/SDFHost.dll",
		"C:/Windows/System32/sdhcinst.dll",
		"C:/Windows/System32/sdiageng.dll",
		"C:/Windows/System32/sdiagnhost.exe",
		"C:/Windows/System32/sdiagprv.dll",
		"C:/Windows/System32/sdiagschd.dll",
		"C:/Windows/System32/sdohlp.dll",
		"C:/Windows/System32/sdrsvc.dll",
		"C:/Windows/System32/sdshext.dll",
		"C:/Windows/System32/Search.ProtocolHandler.MAPI2.dll",
		"C:/Windows/System32/SearchFilterHost.exe",
		"C:/Windows/System32/SearchFolder.dll",
		"C:/Windows/System32/SearchIndexer.exe",
		"C:/Windows/System32/SearchProtocolHost.exe",
		"C:/Windows/System32/SebBackgroundManagerPolicy.dll",
		"C:/Windows/System32/SecConfig.efi",
		"C:/Windows/System32/SecEdit.exe",
		"C:/Windows/System32/sechost.dll",
		"C:/Windows/System32/secinit.exe",
		"C:/Windows/System32/seclogon.dll",
		"C:/Windows/System32/secpol.msc",
		"C:/Windows/System32/secproc.dll",
		"C:/Windows/System32/secproc_isv.dll",
		"C:/Windows/System32/secproc_ssp.dll",
		"C:/Windows/System32/secproc_ssp_isv.dll",
		"C:/Windows/System32/secur32.dll",
		"C:/Windows/System32/SecureBootUpdates",
		"C:/Windows/System32/securekernel.exe",
		"C:/Windows/System32/SecureTimeAggregator.dll",
		"C:/Windows/System32/security.dll",
		"C:/Windows/System32/SecurityAndMaintenance.png",
		"C:/Windows/System32/SecurityAndMaintenance_Alert.png",
		"C:/Windows/System32/SecurityAndMaintenance_Error.png",
		"C:/Windows/System32/SecurityCenterBroker.dll",
		"C:/Windows/System32/SecurityCenterBrokerPS.dll",
		"C:/Windows/System32/SecurityHealthAgent.dll",
		"C:/Windows/System32/SecurityHealthHost.exe",
		"C:/Windows/System32/SecurityHealthProxyStub.dll",
		"C:/Windows/System32/SecurityHealthService.exe",
		"C:/Windows/System32/SecurityHealthSSO.dll",
		"C:/Windows/System32/SecurityHealthSystray.exe",
		"C:/Windows/System32/SEMgrPS.dll",
		"C:/Windows/System32/SEMgrSvc.dll",
		"C:/Windows/System32/sendmail.dll",
		"C:/Windows/System32/Sens.dll",
		"C:/Windows/System32/SensApi.dll",
		"C:/Windows/System32/SenseSubAuth.dll",
		"C:/Windows/System32/SensorDataService.exe",
		"C:/Windows/System32/SensorPerformanceEvents.dll",
		"C:/Windows/System32/SensorsApi.dll",
		"C:/Windows/System32/SensorsClassExtension.dll",
		"C:/Windows/System32/SensorsCpl.dll",
		"C:/Windows/System32/SensorService.dll",
		"C:/Windows/System32/SensorsNativeApi.dll",
		"C:/Windows/System32/SensorsNativeApi.V2.dll",
		"C:/Windows/System32/SensorsUtilsV2.dll",
		"C:/Windows/System32/sensrsvc.dll",
		"C:/Windows/System32/serialui.dll",
		"C:/Windows/System32/ServerManager.exe",
		"C:/Windows/System32/ServerManagerInternal",
		"C:/Windows/System32/services.exe",
		"C:/Windows/System32/services.msc",
		"C:/Windows/System32/ServicingUAPI.dll",
		"C:/Windows/System32/serwvdrv.dll",
		"C:/Windows/System32/SessEnv.dll",
		"C:/Windows/System32/sessionmsg.exe",
		"C:/Windows/System32/setbcdlocale.dll",
		"C:/Windows/System32/sethc.exe",
		"C:/Windows/System32/SetNetworkLocation.dll",
		"C:/Windows/System32/SetNetworkLocationFlyout.dll",
		"C:/Windows/System32/SetProxyCredential.dll",
		"C:/Windows/System32/setspn.exe",
		"C:/Windows/System32/SettingMonitor.dll",
		"C:/Windows/System32/settings.dat",
		"C:/Windows/System32/SettingsEnvironment.Desktop.dll",
		"C:/Windows/System32/SettingsExtensibilityHandlers.dll",
		"C:/Windows/System32/SettingsHandlers_Accessibility.dll",
		"C:/Windows/System32/SettingsHandlers_AppControl.dll",
		"C:/Windows/System32/SettingsHandlers_AppExecutionAlias.dll",
		"C:/Windows/System32/SettingsHandlers_AssignedAccess.dll",
		"C:/Windows/System32/SettingsHandlers_Authentication.dll",
		"C:/Windows/System32/SettingsHandlers_BackgroundApps.dll",
		"C:/Windows/System32/SettingsHandlers_BatteryUsage.dll",
		"C:/Windows/System32/SettingsHandlers_BrowserDeclutter.dll",
		"C:/Windows/System32/SettingsHandlers_CapabilityAccess.dll",
		"C:/Windows/System32/SettingsHandlers_Clipboard.dll",
		"C:/Windows/System32/SettingsHandlers_ClosedCaptioning.dll",
		"C:/Windows/System32/SettingsHandlers_ContentDeliveryManager.dll",
		"C:/Windows/System32/SettingsHandlers_Cortana.dll",
		"C:/Windows/System32/SettingsHandlers_Devices.dll",
		"C:/Windows/System32/SettingsHandlers_Display.dll",
		"C:/Windows/System32/SettingsHandlers_Flights.dll",
		"C:/Windows/System32/SettingsHandlers_Fonts.dll",
		"C:/Windows/System32/SettingsHandlers_ForceSync.dll",
		"C:/Windows/System32/SettingsHandlers_Gaming.dll",
		"C:/Windows/System32/SettingsHandlers_Geolocation.dll",
		"C:/Windows/System32/SettingsHandlers_Gpu.dll",
		"C:/Windows/System32/SettingsHandlers_IME.dll",
		"C:/Windows/System32/SettingsHandlers_InkingTypingPrivacy.dll",
		"C:/Windows/System32/SettingsHandlers_InputPersonalization.dll",
		"C:/Windows/System32/SettingsHandlers_Language.dll",
		"C:/Windows/System32/SettingsHandlers_ManagePhone.dll",
		"C:/Windows/System32/SettingsHandlers_Maps.dll",
		"C:/Windows/System32/SettingsHandlers_Mouse.dll",
		"C:/Windows/System32/SettingsHandlers_Notifications.dll",
		"C:/Windows/System32/SettingsHandlers_nt.dll",
		"C:/Windows/System32/SettingsHandlers_OneCore_BatterySaver.dll",
		"C:/Windows/System32/SettingsHandlers_OneCore_PowerAndSleep.dll",
		"C:/Windows/System32/SettingsHandlers_OneDriveBackup.dll",
		"C:/Windows/System32/SettingsHandlers_OptionalFeatures.dll",
		"C:/Windows/System32/SettingsHandlers_PCDisplay.dll",
		"C:/Windows/System32/SettingsHandlers_Pen.dll",
		"C:/Windows/System32/SettingsHandlers_QuickActions.dll",
		"C:/Windows/System32/SettingsHandlers_Region.dll",
		"C:/Windows/System32/SettingsHandlers_SharedExperiences_Rome.dll",
		"C:/Windows/System32/SettingsHandlers_SIUF.dll",
		"C:/Windows/System32/SettingsHandlers_SpeechPrivacy.dll",
		"C:/Windows/System32/SettingsHandlers_Startup.dll",
		"C:/Windows/System32/SettingsHandlers_StorageSense.dll",
		"C:/Windows/System32/SettingsHandlers_Troubleshoot.dll",
		"C:/Windows/System32/SettingsHandlers_User.dll",
		"C:/Windows/System32/SettingsHandlers_UserAccount.dll",
		"C:/Windows/System32/SettingsHandlers_UserExperience.dll",
		"C:/Windows/System32/SettingsHandlers_WorkAccess.dll",
		"C:/Windows/System32/SettingSync.dll",
		"C:/Windows/System32/SettingSyncCore.dll",
		"C:/Windows/System32/SettingSyncDownloadHelper.dll",
		"C:/Windows/System32/SettingSyncHost.exe",
		"C:/Windows/System32/setup",
		"C:/Windows/System32/setupapi.dll",
		"C:/Windows/System32/setupcl.dll",
		"C:/Windows/System32/setupcl.exe",
		"C:/Windows/System32/setupcln.dll",
		"C:/Windows/System32/setupetw.dll",
		"C:/Windows/System32/setupugc.exe",
		"C:/Windows/System32/setx.exe",
		"C:/Windows/System32/sfc.dll",
		"C:/Windows/System32/sfc.exe",
		"C:/Windows/System32/sfc_os.dll",
		"C:/Windows/System32/shacct.dll",
		"C:/Windows/System32/shacctprofile.dll",
		"C:/Windows/System32/SharedPCCSP.dll",
		"C:/Windows/System32/SharedRealitySvc.dll",
		"C:/Windows/System32/ShareHost.dll",
		"C:/Windows/System32/sharemediacpl.dll",
		"C:/Windows/System32/SHCore.dll",
		"C:/Windows/System32/shdocvw.dll",
		"C:/Windows/System32/shell32.dll",
		"C:/Windows/System32/ShellAppRuntime.exe",
		"C:/Windows/System32/ShellCommonCommonProxyStub.dll",
		"C:/Windows/System32/ShellExperiences",
		"C:/Windows/System32/shellstyle.dll",
		"C:/Windows/System32/shfolder.dll",
		"C:/Windows/System32/shgina.dll",
		"C:/Windows/System32/ShiftJIS.uce",
		"C:/Windows/System32/shimeng.dll",
		"C:/Windows/System32/shimgvw.dll",
		"C:/Windows/System32/shlwapi.dll",
		"C:/Windows/System32/shpafact.dll",
		"C:/Windows/System32/shrpubw.exe",
		"C:/Windows/System32/shsetup.dll",
		"C:/Windows/System32/shsvcs.dll",
		"C:/Windows/System32/shunimpl.dll",
		"C:/Windows/System32/shutdown.exe",
		"C:/Windows/System32/shutdownext.dll",
		"C:/Windows/System32/shutdownux.dll",
		"C:/Windows/System32/shwebsvc.dll",
		"C:/Windows/System32/si-lk",
		"C:/Windows/System32/signdrv.dll",
		"C:/Windows/System32/sigverif.exe",
		"C:/Windows/System32/SIHClient.exe",
		"C:/Windows/System32/sihost.exe",
		"C:/Windows/System32/SimAuth.dll",
		"C:/Windows/System32/SimCfg.dll",
		"C:/Windows/System32/simpdata.tlb",
		"C:/Windows/System32/sk-SK",
		"C:/Windows/System32/skci.dll",
		"C:/Windows/System32/sl-SI",
		"C:/Windows/System32/slc.dll",
		"C:/Windows/System32/slcext.dll",
		"C:/Windows/System32/SleepStudy",
		"C:/Windows/System32/SlideToShutDown.exe",
		"C:/Windows/System32/slmgr",
		"C:/Windows/System32/slmgr.vbs",
		"C:/Windows/System32/slui.exe",
		"C:/Windows/System32/slwga.dll",
		"C:/Windows/System32/SmallRoom.bin",
		"C:/Windows/System32/SmartCardBackgroundPolicy.dll",
		"C:/Windows/System32/SmartcardCredentialProvider.dll",
		"C:/Windows/System32/SmartCardSimulator.dll",
		"C:/Windows/System32/smartscreen.exe",
		"C:/Windows/System32/smartscreenps.dll",
		"C:/Windows/System32/SMBHelperClass.dll",
		"C:/Windows/System32/smbwmiv2.dll",
		"C:/Windows/System32/SMI",
		"C:/Windows/System32/SmiEngine.dll",
		"C:/Windows/System32/smphost.dll",
		"C:/Windows/System32/SmsRouterSvc.dll",
		"C:/Windows/System32/smss.exe",
		"C:/Windows/System32/SndVol.exe",
		"C:/Windows/System32/SndVolSSO.dll",
		"C:/Windows/System32/SnippingTool.exe",
		"C:/Windows/System32/snmpapi.dll",
		"C:/Windows/System32/snmptrap.exe",
		"C:/Windows/System32/Snooze_80.contrast-black.png",
		"C:/Windows/System32/Snooze_80.contrast-white.png",
		"C:/Windows/System32/Snooze_80.png",
		"C:/Windows/System32/socialapis.dll",
		"C:/Windows/System32/softkbd.dll",
		"C:/Windows/System32/softpub.dll",
		"C:/Windows/System32/sort.exe",
		"C:/Windows/System32/SortServer2003Compat.dll",
		"C:/Windows/System32/SortWindows61.dll",
		"C:/Windows/System32/SortWindows62.dll",
		"C:/Windows/System32/SortWindows64.dll",
		"C:/Windows/System32/SortWindows6Compat.dll",
		"C:/Windows/System32/SpaceAgent.exe",
		"C:/Windows/System32/spacebridge.dll",
		"C:/Windows/System32/SpaceControl.dll",
		"C:/Windows/System32/spaceman.exe",
		"C:/Windows/System32/SpatialAudioLicenseSrv.exe",
		"C:/Windows/System32/SpatializerApo.dll",
		"C:/Windows/System32/SpatialStore.dll",
		"C:/Windows/System32/spbcd.dll",
		"C:/Windows/System32/SpeakersSystemToastIcon.contrast-white.png",
		"C:/Windows/System32/SpeakersSystemToastIcon.png",
		"C:/Windows/System32/Spectrum.exe",
		"C:/Windows/System32/SpectrumSyncClient.dll",
		"C:/Windows/System32/Speech",
		"C:/Windows/System32/SpeechPal.dll",
		"C:/Windows/System32/Speech_OneCore",
		"C:/Windows/System32/spfileq.dll",
		"C:/Windows/System32/spinf.dll",
		"C:/Windows/System32/spmpm.dll",
		"C:/Windows/System32/spnet.dll",
		"C:/Windows/System32/spool",
		"C:/Windows/System32/spoolss.dll",
		"C:/Windows/System32/spoolsv.exe",
		"C:/Windows/System32/spopk.dll",
		"C:/Windows/System32/spp",
		"C:/Windows/System32/spp.dll",
		"C:/Windows/System32/sppc.dll",
		"C:/Windows/System32/sppcext.dll",
		"C:/Windows/System32/sppcomapi.dll",
		"C:/Windows/System32/sppcommdlg.dll",
		"C:/Windows/System32/SppExtComObj.Exe",
		"C:/Windows/System32/sppinst.dll",
		"C:/Windows/System32/sppnp.dll",
		"C:/Windows/System32/sppobjs.dll",
		"C:/Windows/System32/sppsvc.exe",
		"C:/Windows/System32/sppui",
		"C:/Windows/System32/sppwinob.dll",
		"C:/Windows/System32/sppwmi.dll",
		"C:/Windows/System32/spwinsat.dll",
		"C:/Windows/System32/spwizeng.dll",
		"C:/Windows/System32/spwizimg.dll",
		"C:/Windows/System32/spwizres.dll",
		"C:/Windows/System32/spwmp.dll",
		"C:/Windows/System32/sqlsrv32.dll",
		"C:/Windows/System32/sqlsrv32.rll",
		"C:/Windows/System32/sqmapi.dll",
		"C:/Windows/System32/sr-Latn-RS",
		"C:/Windows/System32/srchadmin.dll",
		"C:/Windows/System32/srclient.dll",
		"C:/Windows/System32/srcore.dll",
		"C:/Windows/System32/srdelayed.exe",
		"C:/Windows/System32/SrEvents.dll",
		"C:/Windows/System32/SRH.dll",
		"C:/Windows/System32/srhelper.dll",
		"C:/Windows/System32/srm.dll",
		"C:/Windows/System32/srmclient.dll",
		"C:/Windows/System32/srmlib.dll",
		"C:/Windows/System32/srms-apr-v.dat",
		"C:/Windows/System32/srms-apr.dat",
		"C:/Windows/System32/srms.dat",
		"C:/Windows/System32/srmscan.dll",
		"C:/Windows/System32/srmshell.dll",
		"C:/Windows/System32/srmstormod.dll",
		"C:/Windows/System32/srmtrace.dll",
		"C:/Windows/System32/srm_ps.dll",
		"C:/Windows/System32/srpapi.dll",
		"C:/Windows/System32/SrpUxNativeSnapIn.dll",
		"C:/Windows/System32/srrstr.dll",
		"C:/Windows/System32/SrTasks.exe",
		"C:/Windows/System32/sru",
		"C:/Windows/System32/srumapi.dll",
		"C:/Windows/System32/srumsvc.dll",
		"C:/Windows/System32/srvcli.dll",
		"C:/Windows/System32/SrvMgrInst.dll",
		"C:/Windows/System32/srvsvc.dll",
		"C:/Windows/System32/srwmi.dll",
		"C:/Windows/System32/sscore.dll",
		"C:/Windows/System32/sscoreext.dll",
		"C:/Windows/System32/ssdm.dll",
		"C:/Windows/System32/ssdpapi.dll",
		"C:/Windows/System32/ssdpsrv.dll",
		"C:/Windows/System32/sspicli.dll",
		"C:/Windows/System32/sspisrv.dll",
		"C:/Windows/System32/SSShim.dll",
		"C:/Windows/System32/ssText3d.scr",
		"C:/Windows/System32/sstpsvc.dll",
		"C:/Windows/System32/StartTileData.dll",
		"C:/Windows/System32/Startupscan.dll",
		"C:/Windows/System32/StateRepository.Core.dll",
		"C:/Windows/System32/stclient.dll",
		"C:/Windows/System32/stdole2.tlb",
		"C:/Windows/System32/stdole32.tlb",
		"C:/Windows/System32/sti.dll",
		"C:/Windows/System32/sti_ci.dll",
		"C:/Windows/System32/stobject.dll",
		"C:/Windows/System32/StorageContextHandler.dll",
		"C:/Windows/System32/StorageUsage.dll",
		"C:/Windows/System32/storagewmi.dll",
		"C:/Windows/System32/storagewmi_passthru.dll",
		"C:/Windows/System32/stordiag.exe",
		"C:/Windows/System32/storewuauth.dll",
		"C:/Windows/System32/Storprop.dll",
		"C:/Windows/System32/StorSvc.dll",
		"C:/Windows/System32/streamci.dll",
		"C:/Windows/System32/StringFeedbackEngine.dll",
		"C:/Windows/System32/StructuredQuery.dll",
		"C:/Windows/System32/SubAuthLoader.dll",
		"C:/Windows/System32/SubRange.uce",
		"C:/Windows/System32/subst.exe",
		"C:/Windows/System32/sud.dll",
		"C:/Windows/System32/sv-SE",
		"C:/Windows/System32/SvBannerBackground.png",
		"C:/Windows/System32/svchost.exe",
		"C:/Windows/System32/svrmgrnc.dll",
		"C:/Windows/System32/svsvc.dll",
		"C:/Windows/System32/SwitcherDataModel.dll",
		"C:/Windows/System32/swprv.dll",
		"C:/Windows/System32/sxproxy.dll",
		"C:/Windows/System32/sxs.dll",
		"C:/Windows/System32/sxshared.dll",
		"C:/Windows/System32/sxssrv.dll",
		"C:/Windows/System32/sxsstore.dll",
		"C:/Windows/System32/sxstrace.exe",
		"C:/Windows/System32/SyncAppvPublishingServer.exe",
		"C:/Windows/System32/SyncAppvPublishingServer.vbs",
		"C:/Windows/System32/SyncCenter.dll",
		"C:/Windows/System32/SyncController.dll",
		"C:/Windows/System32/SyncHost.exe",
		"C:/Windows/System32/SyncHostps.dll",
		"C:/Windows/System32/SyncInfrastructure.dll",
		"C:/Windows/System32/SyncInfrastructureps.dll",
		"C:/Windows/System32/SyncProxy.dll",
		"C:/Windows/System32/Syncreg.dll",
		"C:/Windows/System32/SyncRes.dll",
		"C:/Windows/System32/SyncSettings.dll",
		"C:/Windows/System32/syncutil.dll",
		"C:/Windows/System32/sysclass.dll",
		"C:/Windows/System32/sysdm.cpl",
		"C:/Windows/System32/SysFxUI.dll",
		"C:/Windows/System32/sysmain.dll",
		"C:/Windows/System32/sysmon.ocx",
		"C:/Windows/System32/sysntfy.dll",
		"C:/Windows/System32/Sysprep",
		"C:/Windows/System32/sysprint.sep",
		"C:/Windows/System32/sysprtj.sep",
		"C:/Windows/System32/SysResetErr.exe",
		"C:/Windows/System32/syssetup.dll",
		"C:/Windows/System32/systemcpl.dll",
		"C:/Windows/System32/SystemEventsBrokerClient.dll",
		"C:/Windows/System32/SystemEventsBrokerServer.dll",
		"C:/Windows/System32/systeminfo.exe",
		"C:/Windows/System32/SystemPropertiesAdvanced.exe",
		"C:/Windows/System32/SystemPropertiesComputerName.exe",
		"C:/Windows/System32/SystemPropertiesDataExecutionPrevention.exe",
		"C:/Windows/System32/SystemPropertiesHardware.exe",
		"C:/Windows/System32/SystemPropertiesPerformance.exe",
		"C:/Windows/System32/SystemPropertiesProtection.exe",
		"C:/Windows/System32/SystemPropertiesRemote.exe",
		"C:/Windows/System32/systemreset.exe",
		"C:/Windows/System32/SystemResetPlatform",
		"C:/Windows/System32/SystemSettings.DataModel.dll",
		"C:/Windows/System32/SystemSettings.DeviceEncryptionHandlers.dll",
		"C:/Windows/System32/SystemSettings.Handlers.dll",
		"C:/Windows/System32/SystemSettings.SettingsExtensibility.dll",
		"C:/Windows/System32/SystemSettings.UserAccountsHandlers.dll",
		"C:/Windows/System32/SystemSettingsAdminFlows.exe",
		"C:/Windows/System32/SystemSettingsBroker.exe",
		"C:/Windows/System32/SystemSettingsRemoveDevice.exe",
		"C:/Windows/System32/SystemSettingsThresholdAdminFlowUI.dll",
		"C:/Windows/System32/SystemSupportInfo.dll",
		"C:/Windows/System32/SystemUWPLauncher.exe",
		"C:/Windows/System32/systray.exe",
		"C:/Windows/System32/t2embed.dll",
		"C:/Windows/System32/ta-in",
		"C:/Windows/System32/ta-lk",
		"C:/Windows/System32/Tabbtn.dll",
		"C:/Windows/System32/TabbtnEx.dll",
		"C:/Windows/System32/tabcal.exe",
		"C:/Windows/System32/TabletPC.cpl",
		"C:/Windows/System32/TabSvc.dll",
		"C:/Windows/System32/takeown.exe",
		"C:/Windows/System32/tapi3.dll",
		"C:/Windows/System32/tapi32.dll",
		"C:/Windows/System32/tapilua.dll",
		"C:/Windows/System32/TapiMigPlugin.dll",
		"C:/Windows/System32/tapiperf.dll",
		"C:/Windows/System32/tapisrv.dll",
		"C:/Windows/System32/TapiSysprep.dll",
		"C:/Windows/System32/tapiui.dll",
		"C:/Windows/System32/TapiUnattend.exe",
		"C:/Windows/System32/tar.exe",
		"C:/Windows/System32/TaskApis.dll",
		"C:/Windows/System32/taskbarcpl.dll",
		"C:/Windows/System32/taskcomp.dll",
		"C:/Windows/System32/TaskFlowDataEngine.dll",
		"C:/Windows/System32/taskhostw.exe",
		"C:/Windows/System32/taskkill.exe",
		"C:/Windows/System32/tasklist.exe",
		"C:/Windows/System32/Taskmgr.exe",
		"C:/Windows/System32/Tasks",
		"C:/Windows/System32/taskschd.dll",
		"C:/Windows/System32/taskschd.msc",
		"C:/Windows/System32/TaskSchdPS.dll",
		"C:/Windows/System32/tbauth.dll",
		"C:/Windows/System32/tbs.dll",
		"C:/Windows/System32/tcblaunch.exe",
		"C:/Windows/System32/tcbloader.dll",
		"C:/Windows/System32/tcmsetup.exe",
		"C:/Windows/System32/tcpbidi.xml",
		"C:/Windows/System32/tcpipcfg.dll",
		"C:/Windows/System32/tcpmib.dll",
		"C:/Windows/System32/tcpmon.dll",
		"C:/Windows/System32/tcpmon.ini",
		"C:/Windows/System32/tcpmonui.dll",
		"C:/Windows/System32/TCPSVCS.EXE",
		"C:/Windows/System32/tdc.ocx",
		"C:/Windows/System32/tdh.dll",
		"C:/Windows/System32/TDLMigration.dll",
		"C:/Windows/System32/TEEManagement64.dll",
		"C:/Windows/System32/telephon.cpl",
		"C:/Windows/System32/TelephonyInteractiveUser.dll",
		"C:/Windows/System32/TelephonyInteractiveUserRes.dll",
		"C:/Windows/System32/tellib.dll",
		"C:/Windows/System32/telnet.exe",
		"C:/Windows/System32/TempSignedLicenseExchangeTask.dll",
		"C:/Windows/System32/TenantRestrictionsPlugin.dll",
		"C:/Windows/System32/termmgr.dll",
		"C:/Windows/System32/termsrv.dll",
		"C:/Windows/System32/tetheringclient.dll",
		"C:/Windows/System32/tetheringconfigsp.dll",
		"C:/Windows/System32/TetheringIeProvider.dll",
		"C:/Windows/System32/TetheringMgr.dll",
		"C:/Windows/System32/tetheringservice.dll",
		"C:/Windows/System32/TetheringStation.dll",
		"C:/Windows/System32/TextInputFramework.dll",
		"C:/Windows/System32/TextInputMethodFormatter.dll",
		"C:/Windows/System32/TextShaping.dll",
		"C:/Windows/System32/th-TH",
		"C:/Windows/System32/themecpl.dll",
		"C:/Windows/System32/Themes.SsfDownload.ScheduledTask.dll",
		"C:/Windows/System32/themeservice.dll",
		"C:/Windows/System32/themeui.dll",
		"C:/Windows/System32/ThirdPartyNoticesBySHS.txt",
		"C:/Windows/System32/threadpoolwinrt.dll",
		"C:/Windows/System32/thumbcache.dll",
		"C:/Windows/System32/ThumbnailExtractionHost.exe",
		"C:/Windows/System32/ti-et",
		"C:/Windows/System32/tier2punctuations.dll",
		"C:/Windows/System32/TieringEngineProxy.dll",
		"C:/Windows/System32/TieringEngineService.exe",
		"C:/Windows/System32/TileDataRepository.dll",
		"C:/Windows/System32/TimeBrokerClient.dll",
		"C:/Windows/System32/TimeBrokerServer.dll",
		"C:/Windows/System32/timedate.cpl",
		"C:/Windows/System32/TimeDateMUICallback.dll",
		"C:/Windows/System32/timeout.exe",
		"C:/Windows/System32/timesync.dll",
		"C:/Windows/System32/TimeSyncTask.dll",
		"C:/Windows/System32/tlscsp.dll",
		"C:/Windows/System32/tokenbinding.dll",
		"C:/Windows/System32/TokenBroker.dll",
		"C:/Windows/System32/TokenBrokerCookies.exe",
		"C:/Windows/System32/TokenBrokerUI.dll",
		"C:/Windows/System32/tpm.msc",
		"C:/Windows/System32/TpmCertResources.dll",
		"C:/Windows/System32/tpmcompc.dll",
		"C:/Windows/System32/TpmCoreProvisioning.dll",
		"C:/Windows/System32/TpmInit.exe",
		"C:/Windows/System32/TpmTasks.dll",
		"C:/Windows/System32/TpmTool.exe",
		"C:/Windows/System32/tpmvsc.dll",
		"C:/Windows/System32/tpmvscmgr.exe",
		"C:/Windows/System32/tpmvscmgrsvr.exe",
		"C:/Windows/System32/tquery.dll",
		"C:/Windows/System32/tr-TR",
		"C:/Windows/System32/tracerpt.exe",
		"C:/Windows/System32/TRACERT.EXE",
		"C:/Windows/System32/traffic.dll",
		"C:/Windows/System32/TransformPPSToWlan.xslt",
		"C:/Windows/System32/TransformPPSToWlanCredentials.xslt",
		"C:/Windows/System32/TransliterationRanker.dll",
		"C:/Windows/System32/TransportDSA.dll",
		"C:/Windows/System32/tree.com",
		"C:/Windows/System32/trie.dll",
		"C:/Windows/System32/trkwks.dll",
		"C:/Windows/System32/TrustedSignalCredProv.dll",
		"C:/Windows/System32/tsbyuv.dll",
		"C:/Windows/System32/tscfgwmi.dll",
		"C:/Windows/System32/tscon.exe",
		"C:/Windows/System32/tsdiscon.exe",
		"C:/Windows/System32/TSErrRedir.dll",
		"C:/Windows/System32/tsf3gip.dll",
		"C:/Windows/System32/tsgqec.dll",
		"C:/Windows/System32/tskill.exe",
		"C:/Windows/System32/tsmf.dll",
		"C:/Windows/System32/TSpkg.dll",
		"C:/Windows/System32/tsPubIconHelper.dll",
		"C:/Windows/System32/tspubwmi.dll",
		"C:/Windows/System32/TSSessionUX.dll",
		"C:/Windows/System32/tssrvlic.dll",
		"C:/Windows/System32/TSTheme.exe",
		"C:/Windows/System32/TsUsbGDCoInstaller.dll",
		"C:/Windows/System32/TsUsbRedirectionGroupPolicyExtension.dll",
		"C:/Windows/System32/TSWbPrxy.exe",
		"C:/Windows/System32/TSWorkspace.dll",
		"C:/Windows/System32/TsWpfWrp.exe",
		"C:/Windows/System32/ttdinject.exe",
		"C:/Windows/System32/ttdloader.dll",
		"C:/Windows/System32/ttdplm.dll",
		"C:/Windows/System32/ttdrecord.dll",
		"C:/Windows/System32/ttdrecordcpu.dll",
		"C:/Windows/System32/TtlsAuth.dll",
		"C:/Windows/System32/TtlsCfg.dll",
		"C:/Windows/System32/TtlsExt.dll",
		"C:/Windows/System32/tttracer.exe",
		"C:/Windows/System32/tvratings.dll",
		"C:/Windows/System32/twext.dll",
		"C:/Windows/System32/twinapi.appcore.dll",
		"C:/Windows/System32/twinapi.dll",
		"C:/Windows/System32/twinui.appcore.dll",
		"C:/Windows/System32/twinui.dll",
		"C:/Windows/System32/twinui.pcshell.dll",
		"C:/Windows/System32/txflog.dll",
		"C:/Windows/System32/txfw32.dll",
		"C:/Windows/System32/typeperf.exe",
		"C:/Windows/System32/tzautoupdate.dll",
		"C:/Windows/System32/tzres.dll",
		"C:/Windows/System32/tzsync.exe",
		"C:/Windows/System32/tzsyncres.dll",
		"C:/Windows/System32/tzutil.exe",
		"C:/Windows/System32/ubpm.dll",
		"C:/Windows/System32/ucmhc.dll",
		"C:/Windows/System32/UCPDMgr.exe",
		"C:/Windows/System32/ucrtbase.dll",
		"C:/Windows/System32/ucrtbased.dll",
		"C:/Windows/System32/ucrtbase_clr0400.dll",
		"C:/Windows/System32/ucrtbase_enclave.dll",
		"C:/Windows/System32/ucsvc.exe",
		"C:/Windows/System32/udhisapi.dll",
		"C:/Windows/System32/uDWM.dll",
		"C:/Windows/System32/UefiCsp.dll",
		"C:/Windows/System32/UevAgentPolicyGenerator.exe",
		"C:/Windows/System32/UevAppMonitor.exe",
		"C:/Windows/System32/UevAppMonitor.exe.config",
		"C:/Windows/System32/UevCustomActionTypes.tlb",
		"C:/Windows/System32/UevTemplateBaselineGenerator.exe",
		"C:/Windows/System32/UevTemplateConfigItemGenerator.exe",
		"C:/Windows/System32/uexfat.dll",
		"C:/Windows/System32/ufat.dll",
		"C:/Windows/System32/UiaManager.dll",
		"C:/Windows/System32/UIAnimation.dll",
		"C:/Windows/System32/UIAutomationCore.dll",
		"C:/Windows/System32/uicom.dll",
		"C:/Windows/System32/UIManagerBrokerps.dll",
		"C:/Windows/System32/UIMgrBroker.exe",
		"C:/Windows/System32/uireng.dll",
		"C:/Windows/System32/UIRibbon.dll",
		"C:/Windows/System32/UIRibbonRes.dll",
		"C:/Windows/System32/uk-UA",
		"C:/Windows/System32/ulib.dll",
		"C:/Windows/System32/umb.dll",
		"C:/Windows/System32/umdmxfrm.dll",
		"C:/Windows/System32/umpdc.dll",
		"C:/Windows/System32/umpnpmgr.dll",
		"C:/Windows/System32/umpo-overrides.dll",
		"C:/Windows/System32/umpo.dll",
		"C:/Windows/System32/umpoext.dll",
		"C:/Windows/System32/umpowmi.dll",
		"C:/Windows/System32/umrdp.dll",
		"C:/Windows/System32/unattend.dll",
		"C:/Windows/System32/unenrollhook.dll",
		"C:/Windows/System32/UnifiedConsent.dll",
		"C:/Windows/System32/unimdm.tsp",
		"C:/Windows/System32/unimdmat.dll",
		"C:/Windows/System32/uniplat.dll",
		"C:/Windows/System32/Unistore.dll",
		"C:/Windows/System32/unlodctr.exe",
		"C:/Windows/System32/UNP",
		"C:/Windows/System32/unregmp2.exe",
		"C:/Windows/System32/untfs.dll",
		"C:/Windows/System32/UpdateAgent.dll",
		"C:/Windows/System32/updatecsp.dll",
		"C:/Windows/System32/UpdateDeploymentProvider.dll",
		"C:/Windows/System32/updatepolicy.dll",
		"C:/Windows/System32/upfc.exe",
		"C:/Windows/System32/UpgradeResultsUI.exe",
		"C:/Windows/System32/upnp.dll",
		"C:/Windows/System32/upnpcont.exe",
		"C:/Windows/System32/upnphost.dll",
		"C:/Windows/System32/UPPrinterInstaller.exe",
		"C:/Windows/System32/UPPrinterInstallsCSP.dll",
		"C:/Windows/System32/upshared.dll",
		"C:/Windows/System32/uReFS.dll",
		"C:/Windows/System32/uReFSv1.dll",
		"C:/Windows/System32/ureg.dll",
		"C:/Windows/System32/url.dll",
		"C:/Windows/System32/urlmon.dll",
		"C:/Windows/System32/UsbCApi.dll",
		"C:/Windows/System32/usbceip.dll",
		"C:/Windows/System32/usbmon.dll",
		"C:/Windows/System32/usbperf.dll",
		"C:/Windows/System32/UsbPmApi.dll",
		"C:/Windows/System32/UsbSettingsHandlers.dll",
		"C:/Windows/System32/UsbTask.dll",
		"C:/Windows/System32/usbui.dll",
		"C:/Windows/System32/user32.dll",
		"C:/Windows/System32/UserAccountBroker.exe",
		"C:/Windows/System32/UserAccountControlSettings.dll",
		"C:/Windows/System32/UserAccountControlSettings.exe",
		"C:/Windows/System32/useractivitybroker.dll",
		"C:/Windows/System32/usercpl.dll",
		"C:/Windows/System32/UserDataAccessRes.dll",
		"C:/Windows/System32/UserDataAccountApis.dll",
		"C:/Windows/System32/UserDataLanguageUtil.dll",
		"C:/Windows/System32/UserDataPlatformHelperUtil.dll",
		"C:/Windows/System32/UserDataService.dll",
		"C:/Windows/System32/UserDataTimeUtil.dll",
		"C:/Windows/System32/UserDataTypeHelperUtil.dll",
		"C:/Windows/System32/UserDeviceRegistration.dll",
		"C:/Windows/System32/UserDeviceRegistration.Ngc.dll",
		"C:/Windows/System32/userenv.dll",
		"C:/Windows/System32/userinit.exe",
		"C:/Windows/System32/userinitext.dll",
		"C:/Windows/System32/UserLanguageProfileCallback.dll",
		"C:/Windows/System32/usermgr.dll",
		"C:/Windows/System32/usermgrcli.dll",
		"C:/Windows/System32/UserMgrProxy.dll",
		"C:/Windows/System32/usk.rs",
		"C:/Windows/System32/usoapi.dll",
		"C:/Windows/System32/UsoClient.exe",
		"C:/Windows/System32/usocoreps.dll",
		"C:/Windows/System32/usocoreworker.exe",
		"C:/Windows/System32/usosvc.dll",
		"C:/Windows/System32/usp10.dll",
		"C:/Windows/System32/ustprov.dll",
		"C:/Windows/System32/UtcDecoderHost.exe",
		"C:/Windows/System32/utcutil.dll",
		"C:/Windows/System32/utildll.dll",
		"C:/Windows/System32/Utilman.exe",
		"C:/Windows/System32/uudf.dll",
		"C:/Windows/System32/UvcModel.dll",
		"C:/Windows/System32/uwfcfgmgmt.dll",
		"C:/Windows/System32/uwfcsp.dll",
		"C:/Windows/System32/uwfservicingapi.dll",
		"C:/Windows/System32/UXInit.dll",
		"C:/Windows/System32/uxlib.dll",
		"C:/Windows/System32/uxlibres.dll",
		"C:/Windows/System32/uxtheme.dll",
		"C:/Windows/System32/vac.dll",
		"C:/Windows/System32/VAN.dll",
		"C:/Windows/System32/Vault.dll",
		"C:/Windows/System32/VaultCDS.dll",
		"C:/Windows/System32/vaultcli.dll",
		"C:/Windows/System32/VaultCmd.exe",
		"C:/Windows/System32/VaultRoaming.dll",
		"C:/Windows/System32/vaultsvc.dll",
		"C:/Windows/System32/VBICodec.ax",
		"C:/Windows/System32/vbisurf.ax",
		"C:/Windows/System32/vbsapi.dll",
		"C:/Windows/System32/vbscript.dll",
		"C:/Windows/System32/vbssysprep.dll",
		"C:/Windows/System32/vcamp110.dll",
		"C:/Windows/System32/vcamp120.dll",
		"C:/Windows/System32/vcamp140.dll",
		"C:/Windows/System32/vcamp140d.dll",
		"C:/Windows/System32/VCardParser.dll",
		"C:/Windows/System32/vccorlib110.dll",
		"C:/Windows/System32/vccorlib120.dll",
		"C:/Windows/System32/vccorlib140.dll",
		"C:/Windows/System32/vccorlib140d.dll",
		"C:/Windows/System32/vcomp100.dll",
		"C:/Windows/System32/vcomp110.dll",
		"C:/Windows/System32/vcomp120.dll",
		"C:/Windows/System32/vcomp140.dll",
		"C:/Windows/System32/vcomp140d.dll",
		"C:/Windows/System32/vcruntime140.dll",
		"C:/Windows/System32/vcruntime140d.dll",
		"C:/Windows/System32/vcruntime140_1.dll",
		"C:/Windows/System32/vcruntime140_1d.dll",
		"C:/Windows/System32/vcruntime140_1_clr0400.dll",
		"C:/Windows/System32/vcruntime140_clr0400.dll",
		"C:/Windows/System32/vcruntime140_threads.dll",
		"C:/Windows/System32/vcruntime140_threadsd.dll",
		"C:/Windows/System32/vds.exe",
		"C:/Windows/System32/vdsbas.dll",
		"C:/Windows/System32/vdsdyn.dll",
		"C:/Windows/System32/vdsldr.exe",
		"C:/Windows/System32/vdsutil.dll",
		"C:/Windows/System32/vdsvd.dll",
		"C:/Windows/System32/vds_ps.dll",
		"C:/Windows/System32/verclsid.exe",
		"C:/Windows/System32/verifier.dll",
		"C:/Windows/System32/verifier.exe",
		"C:/Windows/System32/verifiergui.exe",
		"C:/Windows/System32/version.dll",
		"C:/Windows/System32/vertdll.dll",
		"C:/Windows/System32/vfbasics.dll",
		"C:/Windows/System32/vfcompat.dll",
		"C:/Windows/System32/vfcuzz.dll",
		"C:/Windows/System32/vfluapriv.dll",
		"C:/Windows/System32/vfnet.dll",
		"C:/Windows/System32/vfntlmless.dll",
		"C:/Windows/System32/vfnws.dll",
		"C:/Windows/System32/vfpapi.dll",
		"C:/Windows/System32/vfpctrl.exe",
		"C:/Windows/System32/vfprint.dll",
		"C:/Windows/System32/vfprintpthelper.dll",
		"C:/Windows/System32/vfrdvcompat.dll",
		"C:/Windows/System32/vfuprov.dll",
		"C:/Windows/System32/vfwwdm32.dll",
		"C:/Windows/System32/VhfUm.dll",
		"C:/Windows/System32/vid.dll",
		"C:/Windows/System32/vidcap.ax",
		"C:/Windows/System32/VideoHandlers.dll",
		"C:/Windows/System32/VIDRESZR.DLL",
		"C:/Windows/System32/virtdisk.dll",
		"C:/Windows/System32/virtmgmt.msc",
		"C:/Windows/System32/VmApplicationHealthMonitorProxy.dll",
		"C:/Windows/System32/vmbuspipe.dll",
		"C:/Windows/System32/vmbuspiper.dll",
		"C:/Windows/System32/vmbusvdev.dll",
		"C:/Windows/System32/VmChipset Third-Party Notices.txt",
		"C:/Windows/System32/vmchipset.dll",
		"C:/Windows/System32/vmcompute.dll",
		"C:/Windows/System32/vmcompute.exe",
		"C:/Windows/System32/VmComputeAgent.exe",
		"C:/Windows/System32/vmcomputeeventlog.dll",
		"C:/Windows/System32/VmComputeProxy.dll",
		"C:/Windows/System32/vmconnect.exe",
		"C:/Windows/System32/VmCrashDump.dll",
		"C:/Windows/System32/vmdevicehost.dll",
		"C:/Windows/System32/vmdynmem.dll",
		"C:/Windows/System32/vmflexio.dll",
		"C:/Windows/System32/vmiccore.dll",
		"C:/Windows/System32/vmickrnl.dll",
		"C:/Windows/System32/vmictimeprovider.dll",
		"C:/Windows/System32/vmnetbridge.dll",
		"C:/Windows/System32/vmpmem.dll",
		"C:/Windows/System32/vmprox.dll",
		"C:/Windows/System32/vmrdvcore.dll",
		"C:/Windows/System32/vmserial.dll",
		"C:/Windows/System32/vmsif.dll",
		"C:/Windows/System32/vmsifcore.dll",
		"C:/Windows/System32/vmsifproxystub.dll",
		"C:/Windows/System32/vmsmb.dll",
		"C:/Windows/System32/vmstaging.dll",
		"C:/Windows/System32/VmSynthNic.dll",
		"C:/Windows/System32/vmsynthstor.dll",
		"C:/Windows/System32/vmuidevices.dll",
		"C:/Windows/System32/vmusrv.dll",
		"C:/Windows/System32/vmvirtio.dll",
		"C:/Windows/System32/vmvpci.dll",
		"C:/Windows/System32/vmwp.exe",
		"C:/Windows/System32/vmwpctrl.dll",
		"C:/Windows/System32/vmwpevents.dll",
		"C:/Windows/System32/vnetlib64.dll",
		"C:/Windows/System32/VocabRoamingHandler.dll",
		"C:/Windows/System32/VoiceActivationManager.dll",
		"C:/Windows/System32/VoipRT.dll",
		"C:/Windows/System32/vp9fs.dll",
		"C:/Windows/System32/vpnike.dll",
		"C:/Windows/System32/vpnikeapi.dll",
		"C:/Windows/System32/VpnSohDesktop.dll",
		"C:/Windows/System32/VPNv2CSP.dll",
		"C:/Windows/System32/VrdUmed.dll",
		"C:/Windows/System32/vrfcore.dll",
		"C:/Windows/System32/VscMgrPS.dll",
		"C:/Windows/System32/vsocklib.dll",
		"C:/Windows/System32/vssadmin.exe",
		"C:/Windows/System32/vssapi.dll",
		"C:/Windows/System32/vsstrace.dll",
		"C:/Windows/System32/VSSVC.exe",
		"C:/Windows/System32/vss_ps.dll",
		"C:/Windows/System32/vulkan-1-999-0-0-0.dll",
		"C:/Windows/System32/vulkan-1.dll",
		"C:/Windows/System32/vulkaninfo-1-999-0-0-0.exe",
		"C:/Windows/System32/vulkaninfo.exe",
		"C:/Windows/System32/w32time.dll",
		"C:/Windows/System32/w32tm.exe",
		"C:/Windows/System32/w32topl.dll",
		"C:/Windows/System32/WaaSAssessment.dll",
		"C:/Windows/System32/WaaSMedicAgent.exe",
		"C:/Windows/System32/WaaSMedicCapsule.dll",
		"C:/Windows/System32/WaaSMedicPS.dll",
		"C:/Windows/System32/WaaSMedicSvc.dll",
		"C:/Windows/System32/WABSyncProvider.dll",
		"C:/Windows/System32/waitfor.exe",
		"C:/Windows/System32/WalletBackgroundServiceProxy.dll",
		"C:/Windows/System32/WalletProxy.dll",
		"C:/Windows/System32/WalletService.dll",
		"C:/Windows/System32/WallpaperHost.exe",
		"C:/Windows/System32/wavemsp.dll",
		"C:/Windows/System32/wbadmin.exe",
		"C:/Windows/System32/wbem",
		"C:/Windows/System32/wbemcomn.dll",
		"C:/Windows/System32/wbengine.exe",
		"C:/Windows/System32/wbiosrvc.dll",
		"C:/Windows/System32/wci.dll",
		"C:/Windows/System32/wcimage.dll",
		"C:/Windows/System32/wcmapi.dll",
		"C:/Windows/System32/wcmcsp.dll",
		"C:/Windows/System32/wcmsvc.dll",
		"C:/Windows/System32/WCN",
		"C:/Windows/System32/WcnApi.dll",
		"C:/Windows/System32/wcncsvc.dll",
		"C:/Windows/System32/WcnEapAuthProxy.dll",
		"C:/Windows/System32/WcnEapPeerProxy.dll",
		"C:/Windows/System32/WcnNetsh.dll",
		"C:/Windows/System32/wcnwiz.dll",
		"C:/Windows/System32/wcsetupagent.exe",
		"C:/Windows/System32/wc_storage.dll",
		"C:/Windows/System32/wdc.dll",
		"C:/Windows/System32/WDI",
		"C:/Windows/System32/wdi.dll",
		"C:/Windows/System32/wdigest.dll",
		"C:/Windows/System32/wdmaud.drv",
		"C:/Windows/System32/wdscore.dll",
		"C:/Windows/System32/WdsUnattendTemplate.xml",
		"C:/Windows/System32/WEB.rs",
		"C:/Windows/System32/webauthn.dll",
		"C:/Windows/System32/WebcamUi.dll",
		"C:/Windows/System32/webcheck.dll",
		"C:/Windows/System32/WebClnt.dll",
		"C:/Windows/System32/webio.dll",
		"C:/Windows/System32/webplatstorageserver.dll",
		"C:/Windows/System32/WebRuntimeManager.dll",
		"C:/Windows/System32/webservices.dll",
		"C:/Windows/System32/Websocket.dll",
		"C:/Windows/System32/wecapi.dll",
		"C:/Windows/System32/wecsvc.dll",
		"C:/Windows/System32/wecutil.exe",
		"C:/Windows/System32/wephostsvc.dll",
		"C:/Windows/System32/wer.dll",
		"C:/Windows/System32/werconcpl.dll",
		"C:/Windows/System32/wercplsupport.dll",
		"C:/Windows/System32/werdiagcontroller.dll",
		"C:/Windows/System32/WerEnc.dll",
		"C:/Windows/System32/weretw.dll",
		"C:/Windows/System32/WerFault.exe",
		"C:/Windows/System32/WerFaultSecure.exe",
		"C:/Windows/System32/wermgr.exe",
		"C:/Windows/System32/wersvc.dll",
		"C:/Windows/System32/werui.dll",
		"C:/Windows/System32/wevtapi.dll",
		"C:/Windows/System32/wevtfwd.dll",
		"C:/Windows/System32/wevtsvc.dll",
		"C:/Windows/System32/wevtutil.exe",
		"C:/Windows/System32/wextract.exe",
		"C:/Windows/System32/WF.msc",
		"C:/Windows/System32/wfapigp.dll",
		"C:/Windows/System32/wfdprov.dll",
		"C:/Windows/System32/WFDSConMgr.dll",
		"C:/Windows/System32/WFDSConMgrSvc.dll",
		"C:/Windows/System32/WfHC.dll",
		"C:/Windows/System32/WFS.exe",
		"C:/Windows/System32/WFSR.dll",
		"C:/Windows/System32/whealogr.dll",
		"C:/Windows/System32/where.exe",
		"C:/Windows/System32/whhelper.dll",
		"C:/Windows/System32/whoami.exe",
		"C:/Windows/System32/wiaacmgr.exe",
		"C:/Windows/System32/wiaaut.dll",
		"C:/Windows/System32/wiadefui.dll",
		"C:/Windows/System32/wiadss.dll",
		"C:/Windows/System32/WiaExtensionHost64.dll",
		"C:/Windows/System32/wiarpc.dll",
		"C:/Windows/System32/wiascanprofiles.dll",
		"C:/Windows/System32/wiaservc.dll",
		"C:/Windows/System32/wiashext.dll",
		"C:/Windows/System32/wiatrace.dll",
		"C:/Windows/System32/wiawow64.exe",
		"C:/Windows/System32/WiFiCloudStore.dll",
		"C:/Windows/System32/WiFiConfigSP.dll",
		"C:/Windows/System32/wifidatacapabilityhandler.dll",
		"C:/Windows/System32/WiFiDisplay.dll",
		"C:/Windows/System32/wifinetworkmanager.dll",
		"C:/Windows/System32/wifitask.exe",
		"C:/Windows/System32/WimBootCompress.ini",
		"C:/Windows/System32/wimgapi.dll",
		"C:/Windows/System32/wimserv.exe",
		"C:/Windows/System32/win32appinventorycsp.dll",
		"C:/Windows/System32/Win32AppSettingsProvider.dll",
		"C:/Windows/System32/win32calc.exe",
		"C:/Windows/System32/Win32CompatibilityAppraiserCSP.dll",
		"C:/Windows/System32/win32k.sys",
		"C:/Windows/System32/win32kbase.sys",
		"C:/Windows/System32/win32kfull.sys",
		"C:/Windows/System32/win32kns.sys",
		"C:/Windows/System32/win32spl.dll",
		"C:/Windows/System32/win32u.dll",
		"C:/Windows/System32/Win32_DeviceGuard.dll",
		"C:/Windows/System32/winbio.dll",
		"C:/Windows/System32/WinBioDatabase",
		"C:/Windows/System32/WinBioDataModel.dll",
		"C:/Windows/System32/WinBioDataModelOOBE.exe",
		"C:/Windows/System32/winbioext.dll",
		"C:/Windows/System32/WinBioPlugIns",
		"C:/Windows/System32/winbrand.dll",
		"C:/Windows/System32/wincorlib.dll",
		"C:/Windows/System32/wincredprovider.dll",
		"C:/Windows/System32/wincredui.dll",
		"C:/Windows/System32/WinCsFlags.exe",
		"C:/Windows/System32/WindowManagement.dll",
		"C:/Windows/System32/WindowManagementAPI.dll",
		"C:/Windows/System32/Windows.AccountsControl.dll",
		"C:/Windows/System32/Windows.AI.MachineLearning.dll",
		"C:/Windows/System32/Windows.AI.MachineLearning.Preview.dll",
		"C:/Windows/System32/Windows.ApplicationModel.Background.SystemEventsBroker.dll",
		"C:/Windows/System32/Windows.ApplicationModel.Background.TimeBroker.dll",
		"C:/Windows/System32/Windows.ApplicationModel.ConversationalAgent.dll",
		"C:/Windows/System32/windows.applicationmodel.conversationalagent.internal.proxystub.dll",
		"C:/Windows/System32/windows.applicationmodel.conversationalagent.proxystub.dll",
		"C:/Windows/System32/Windows.ApplicationModel.Core.dll",
		"C:/Windows/System32/windows.applicationmodel.datatransfer.dll",
		"C:/Windows/System32/Windows.ApplicationModel.dll",
		"C:/Windows/System32/Windows.ApplicationModel.LockScreen.dll",
		"C:/Windows/System32/Windows.ApplicationModel.Store.dll",
		"C:/Windows/System32/Windows.ApplicationModel.Store.Preview.DOSettings.dll",
		"C:/Windows/System32/Windows.ApplicationModel.Store.TestingFramework.dll",
		"C:/Windows/System32/Windows.ApplicationModel.Wallet.dll",
		"C:/Windows/System32/Windows.CloudStore.dll",
		"C:/Windows/System32/Windows.CloudStore.Schema.DesktopShell.dll",
		"C:/Windows/System32/Windows.CloudStore.Schema.Shell.dll",
		"C:/Windows/System32/Windows.Cortana.Desktop.dll",
		"C:/Windows/System32/Windows.Cortana.OneCore.dll",
		"C:/Windows/System32/Windows.Cortana.ProxyStub.dll",
		"C:/Windows/System32/Windows.Data.Activities.dll",
		"C:/Windows/System32/Windows.Data.Pdf.dll",
		"C:/Windows/System32/Windows.Devices.AllJoyn.dll",
		"C:/Windows/System32/Windows.Devices.Background.dll",
		"C:/Windows/System32/Windows.Devices.Background.ps.dll",
		"C:/Windows/System32/Windows.Devices.Bluetooth.dll",
		"C:/Windows/System32/Windows.Devices.Custom.dll",
		"C:/Windows/System32/Windows.Devices.Custom.ps.dll",
		"C:/Windows/System32/Windows.Devices.Enumeration.dll",
		"C:/Windows/System32/Windows.Devices.Haptics.dll",
		"C:/Windows/System32/Windows.Devices.HumanInterfaceDevice.dll",
		"C:/Windows/System32/Windows.Devices.Lights.dll",
		"C:/Windows/System32/Windows.Devices.LowLevel.dll",
		"C:/Windows/System32/Windows.Devices.Midi.dll",
		"C:/Windows/System32/Windows.Devices.Perception.dll",
		"C:/Windows/System32/Windows.Devices.Picker.dll",
		"C:/Windows/System32/Windows.Devices.PointOfService.dll",
		"C:/Windows/System32/Windows.Devices.Portable.dll",
		"C:/Windows/System32/Windows.Devices.Printers.dll",
		"C:/Windows/System32/Windows.Devices.Printers.Extensions.dll",
		"C:/Windows/System32/Windows.Devices.Radios.dll",
		"C:/Windows/System32/Windows.Devices.Scanners.dll",
		"C:/Windows/System32/Windows.Devices.Sensors.dll",
		"C:/Windows/System32/Windows.Devices.SerialCommunication.dll",
		"C:/Windows/System32/Windows.Devices.SmartCards.dll",
		"C:/Windows/System32/Windows.Devices.SmartCards.Phone.dll",
		"C:/Windows/System32/Windows.Devices.Usb.dll",
		"C:/Windows/System32/Windows.Devices.WiFi.dll",
		"C:/Windows/System32/Windows.Devices.WiFiDirect.dll",
		"C:/Windows/System32/Windows.Energy.dll",
		"C:/Windows/System32/Windows.FileExplorer.Common.dll",
		"C:/Windows/System32/Windows.Gaming.Input.dll",
		"C:/Windows/System32/Windows.Gaming.Preview.dll",
		"C:/Windows/System32/Windows.Gaming.UI.GameBar.dll",
		"C:/Windows/System32/Windows.Gaming.XboxLive.Storage.dll",
		"C:/Windows/System32/Windows.Globalization.dll",
		"C:/Windows/System32/Windows.Globalization.Fontgroups.dll",
		"C:/Windows/System32/Windows.Globalization.PhoneNumberFormatting.dll",
		"C:/Windows/System32/Windows.Graphics.Display.BrightnessOverride.dll",
		"C:/Windows/System32/Windows.Graphics.Display.DisplayEnhancementOverride.dll",
		"C:/Windows/System32/Windows.Graphics.dll",
		"C:/Windows/System32/Windows.Graphics.Printing.3D.dll",
		"C:/Windows/System32/Windows.Graphics.Printing.dll",
		"C:/Windows/System32/Windows.Graphics.Printing.Workflow.dll",
		"C:/Windows/System32/Windows.Graphics.Printing.Workflow.Native.dll",
		"C:/Windows/System32/Windows.Help.Runtime.dll",
		"C:/Windows/System32/windows.immersiveshell.serviceprovider.dll",
		"C:/Windows/System32/Windows.Internal.AdaptiveCards.XamlCardRenderer.dll",
		"C:/Windows/System32/Windows.Internal.Bluetooth.dll",
		"C:/Windows/System32/Windows.Internal.CapturePicker.Desktop.dll",
		"C:/Windows/System32/Windows.Internal.CapturePicker.dll",
		"C:/Windows/System32/Windows.Internal.Devices.Sensors.dll",
		"C:/Windows/System32/Windows.Internal.Graphics.Display.DisplayColorManagement.dll",
		"C:/Windows/System32/Windows.Internal.Graphics.Display.DisplayEnhancementManagement.dll",
		"C:/Windows/System32/Windows.Internal.Management.dll",
		"C:/Windows/System32/Windows.Internal.PlatformExtension.DevicePickerExperience.dll",
		"C:/Windows/System32/Windows.Internal.PlatformExtension.MiracastBannerExperience.dll",
		"C:/Windows/System32/Windows.Internal.PredictionUnit.dll",
		"C:/Windows/System32/Windows.Internal.SecurityMitigationsBroker.dll",
		"C:/Windows/System32/Windows.Internal.Shell.Broker.dll",
		"C:/Windows/System32/windows.internal.shellcommon.AccountsControlExperience.dll",
		"C:/Windows/System32/windows.internal.shellcommon.AppResolverModal.dll",
		"C:/Windows/System32/Windows.Internal.ShellCommon.Broker.dll",
		"C:/Windows/System32/windows.internal.shellcommon.FilePickerExperienceMEM.dll",
		"C:/Windows/System32/Windows.Internal.ShellCommon.PrintExperience.dll",
		"C:/Windows/System32/windows.internal.shellcommon.shareexperience.dll",
		"C:/Windows/System32/windows.internal.shellcommon.TokenBrokerModal.dll",
		"C:/Windows/System32/Windows.Internal.Signals.dll",
		"C:/Windows/System32/Windows.Internal.System.UserProfile.dll",
		"C:/Windows/System32/Windows.Internal.Taskbar.dll",
		"C:/Windows/System32/Windows.Internal.UI.BioEnrollment.ProxyStub.dll",
		"C:/Windows/System32/Windows.Internal.UI.Logon.ProxyStub.dll",
		"C:/Windows/System32/Windows.Internal.UI.Shell.WindowTabManager.dll",
		"C:/Windows/System32/Windows.Management.EnrollmentStatusTracking.ConfigProvider.dll",
		"C:/Windows/System32/Windows.Management.InprocObjects.dll",
		"C:/Windows/System32/Windows.Management.ModernDeployment.ConfigProviders.dll",
		"C:/Windows/System32/Windows.Management.Provisioning.ProxyStub.dll",
		"C:/Windows/System32/Windows.Management.Service.dll",
		"C:/Windows/System32/Windows.Management.Workplace.dll",
		"C:/Windows/System32/Windows.Management.Workplace.WorkplaceSettings.dll",
		"C:/Windows/System32/Windows.Media.Audio.dll",
		"C:/Windows/System32/Windows.Media.BackgroundMediaPlayback.dll",
		"C:/Windows/System32/Windows.Media.BackgroundPlayback.exe",
		"C:/Windows/System32/Windows.Media.Devices.dll",
		"C:/Windows/System32/Windows.Media.dll",
		"C:/Windows/System32/Windows.Media.Editing.dll",
		"C:/Windows/System32/Windows.Media.FaceAnalysis.dll",
		"C:/Windows/System32/Windows.Media.Import.dll",
		"C:/Windows/System32/Windows.Media.MediaControl.dll",
		"C:/Windows/System32/Windows.Media.Ocr.dll",
		"C:/Windows/System32/Windows.Media.Playback.BackgroundMediaPlayer.dll",
		"C:/Windows/System32/Windows.Media.Playback.MediaPlayer.dll",
		"C:/Windows/System32/Windows.Media.Playback.ProxyStub.dll",
		"C:/Windows/System32/Windows.Media.Protection.PlayReady.dll",
		"C:/Windows/System32/Windows.Media.Renewal.dll",
		"C:/Windows/System32/Windows.Media.Speech.dll",
		"C:/Windows/System32/Windows.Media.Speech.UXRes.dll",
		"C:/Windows/System32/Windows.Media.Streaming.dll",
		"C:/Windows/System32/Windows.Media.Streaming.ps.dll",
		"C:/Windows/System32/Windows.Mirage.dll",
		"C:/Windows/System32/Windows.Mirage.Internal.dll",
		"C:/Windows/System32/Windows.Networking.BackgroundTransfer.BackgroundManagerPolicy.dll",
		"C:/Windows/System32/Windows.Networking.BackgroundTransfer.ContentPrefetchTask.dll",
		"C:/Windows/System32/Windows.Networking.BackgroundTransfer.dll",
		"C:/Windows/System32/Windows.Networking.Connectivity.dll",
		"C:/Windows/System32/Windows.Networking.dll",
		"C:/Windows/System32/Windows.Networking.HostName.dll",
		"C:/Windows/System32/Windows.Networking.NetworkOperators.ESim.dll",
		"C:/Windows/System32/Windows.Networking.NetworkOperators.HotspotAuthentication.dll",
		"C:/Windows/System32/Windows.Networking.Proximity.dll",
		"C:/Windows/System32/Windows.Networking.ServiceDiscovery.Dnssd.dll",
		"C:/Windows/System32/Windows.Networking.Sockets.PushEnabledApplication.dll",
		"C:/Windows/System32/Windows.Networking.UX.EapRequestHandler.dll",
		"C:/Windows/System32/Windows.Networking.Vpn.dll",
		"C:/Windows/System32/Windows.Networking.XboxLive.ProxyStub.dll",
		"C:/Windows/System32/Windows.Payments.dll",
		"C:/Windows/System32/Windows.Perception.Stub.dll",
		"C:/Windows/System32/Windows.Security.Authentication.Identity.Provider.dll",
		"C:/Windows/System32/Windows.Security.Authentication.OnlineId.dll",
		"C:/Windows/System32/Windows.Security.Authentication.Web.Core.dll",
		"C:/Windows/System32/Windows.Security.Credentials.UI.CredentialPicker.dll",
		"C:/Windows/System32/Windows.Security.Credentials.UI.UserConsentVerifier.dll",
		"C:/Windows/System32/Windows.Security.Integrity.dll",
		"C:/Windows/System32/Windows.Services.TargetedContent.dll",
		"C:/Windows/System32/Windows.SharedPC.AccountManager.dll",
		"C:/Windows/System32/Windows.SharedPC.CredentialProvider.dll",
		"C:/Windows/System32/Windows.Shell.BlueLightReduction.dll",
		"C:/Windows/System32/Windows.Shell.ServiceHostBuilder.dll",
		"C:/Windows/System32/Windows.Shell.StartLayoutPopulationEvents.dll",
		"C:/Windows/System32/Windows.StateRepository.dll",
		"C:/Windows/System32/Windows.StateRepositoryBroker.dll",
		"C:/Windows/System32/Windows.StateRepositoryClient.dll",
		"C:/Windows/System32/Windows.StateRepositoryCore.dll",
		"C:/Windows/System32/Windows.StateRepositoryPS.dll",
		"C:/Windows/System32/Windows.StateRepositoryUpgrade.dll",
		"C:/Windows/System32/Windows.Storage.ApplicationData.dll",
		"C:/Windows/System32/Windows.Storage.Compression.dll",
		"C:/Windows/System32/windows.storage.dll",
		"C:/Windows/System32/Windows.Storage.OneCore.dll",
		"C:/Windows/System32/Windows.Storage.Search.dll",
		"C:/Windows/System32/Windows.System.Diagnostics.dll",
		"C:/Windows/System32/Windows.System.Diagnostics.Telemetry.PlatformTelemetryClient.dll",
		"C:/Windows/System32/Windows.System.Diagnostics.TraceReporting.PlatformDiagnosticActions.dll",
		"C:/Windows/System32/Windows.System.Launcher.dll",
		"C:/Windows/System32/Windows.System.Profile.HardwareId.dll",
		"C:/Windows/System32/Windows.System.Profile.PlatformDiagnosticsAndUsageDataSettings.dll",
		"C:/Windows/System32/Windows.System.Profile.RetailInfo.dll",
		"C:/Windows/System32/Windows.System.Profile.SystemId.dll",
		"C:/Windows/System32/Windows.System.Profile.SystemManufacturers.dll",
		"C:/Windows/System32/Windows.System.RemoteDesktop.dll",
		"C:/Windows/System32/Windows.System.SystemManagement.dll",
		"C:/Windows/System32/Windows.System.UserDeviceAssociation.dll",
		"C:/Windows/System32/Windows.System.UserProfile.DiagnosticsSettings.dll",
		"C:/Windows/System32/Windows.UI.Accessibility.dll",
		"C:/Windows/System32/Windows.UI.AppDefaults.dll",
		"C:/Windows/System32/Windows.UI.BioFeedback.dll",
		"C:/Windows/System32/Windows.UI.BlockedShutdown.dll",
		"C:/Windows/System32/Windows.UI.Core.TextInput.dll",
		"C:/Windows/System32/Windows.UI.Cred.dll",
		"C:/Windows/System32/Windows.UI.CredDialogController.dll",
		"C:/Windows/System32/Windows.UI.dll",
		"C:/Windows/System32/Windows.UI.FileExplorer.dll",
		"C:/Windows/System32/Windows.UI.Immersive.dll",
		"C:/Windows/System32/Windows.UI.Input.Inking.Analysis.dll",
		"C:/Windows/System32/Windows.UI.Input.Inking.dll",
		"C:/Windows/System32/Windows.UI.Internal.Input.ExpressiveInput.dll",
		"C:/Windows/System32/Windows.UI.Internal.Input.ExpressiveInput.Resource.dll",
		"C:/Windows/System32/Windows.UI.Logon.dll",
		"C:/Windows/System32/Windows.UI.NetworkUXController.dll",
		"C:/Windows/System32/Windows.UI.PicturePassword.dll",
		"C:/Windows/System32/Windows.UI.Search.dll",
		"C:/Windows/System32/Windows.UI.Shell.dll",
		"C:/Windows/System32/Windows.UI.Shell.Internal.AdaptiveCards.dll",
		"C:/Windows/System32/Windows.UI.Storage.dll",
		"C:/Windows/System32/Windows.UI.Xaml.Controls.dll",
		"C:/Windows/System32/Windows.UI.Xaml.dll",
		"C:/Windows/System32/Windows.UI.Xaml.InkControls.dll",
		"C:/Windows/System32/Windows.UI.Xaml.Maps.dll",
		"C:/Windows/System32/Windows.UI.Xaml.Phone.dll",
		"C:/Windows/System32/Windows.UI.Xaml.Resources.19h1.dll",
		"C:/Windows/System32/Windows.UI.Xaml.Resources.Common.dll",
		"C:/Windows/System32/Windows.UI.Xaml.Resources.rs1.dll",
		"C:/Windows/System32/Windows.UI.Xaml.Resources.rs2.dll",
		"C:/Windows/System32/Windows.UI.Xaml.Resources.rs3.dll",
		"C:/Windows/System32/Windows.UI.Xaml.Resources.rs4.dll",
		"C:/Windows/System32/Windows.UI.Xaml.Resources.rs5.dll",
		"C:/Windows/System32/Windows.UI.Xaml.Resources.th.dll",
		"C:/Windows/System32/Windows.UI.Xaml.Resources.win81.dll",
		"C:/Windows/System32/Windows.UI.Xaml.Resources.win8rtm.dll",
		"C:/Windows/System32/Windows.UI.XamlHost.dll",
		"C:/Windows/System32/Windows.WARP.JITService.dll",
		"C:/Windows/System32/Windows.WARP.JITService.exe",
		"C:/Windows/System32/Windows.Web.Diagnostics.dll",
		"C:/Windows/System32/Windows.Web.dll",
		"C:/Windows/System32/Windows.Web.Http.dll",
		"C:/Windows/System32/WindowsActionDialog.exe",
		"C:/Windows/System32/WindowsCodecs.dll",
		"C:/Windows/System32/WindowsCodecsExt.dll",
		"C:/Windows/System32/WindowsCodecsRaw.dll",
		"C:/Windows/System32/WindowsCodecsRaw.txt",
		"C:/Windows/System32/WindowsDefaultHeatProcessor.dll",
		"C:/Windows/System32/windowsdefenderapplicationguardcsp.dll",
		"C:/Windows/System32/WindowsInternal.ComposableShell.ComposerFramework.dll",
		"C:/Windows/System32/WindowsInternal.ComposableShell.DesktopHosting.dll",
		"C:/Windows/System32/WindowsInternal.Shell.CompUiActivation.dll",
		"C:/Windows/System32/WindowsIoTCsp.dll",
		"C:/Windows/System32/windowslivelogin.dll",
		"C:/Windows/System32/WindowsManagementServiceWinRt.ProxyStub.dll",
		"C:/Windows/System32/windowsperformancerecordercontrol.dll",
		"C:/Windows/System32/WindowsPowerShell",
		"C:/Windows/System32/WindowsSandbox.exe",
		"C:/Windows/System32/WindowsSandboxClient.exe",
		"C:/Windows/System32/WindowsSecurityIcon.png",
		"C:/Windows/System32/windowsudk.shellcommon.dll",
		"C:/Windows/System32/WindowsUpdateElevatedInstaller.exe",
		"C:/Windows/System32/winethc.dll",
		"C:/Windows/System32/winevt",
		"C:/Windows/System32/WinFax.dll",
		"C:/Windows/System32/winhttp.dll",
		"C:/Windows/System32/winhttpcom.dll",
		"C:/Windows/System32/WinHvEmulation.dll",
		"C:/Windows/System32/WinHvPlatform.dll",
		"C:/Windows/System32/wininet.dll",
		"C:/Windows/System32/wininetlui.dll",
		"C:/Windows/System32/wininit.exe",
		"C:/Windows/System32/wininitext.dll",
		"C:/Windows/System32/winipcfile.dll",
		"C:/Windows/System32/winipcsecproc.dll",
		"C:/Windows/System32/winipsec.dll",
		"C:/Windows/System32/winjson.dll",
		"C:/Windows/System32/Winlangdb.dll",
		"C:/Windows/System32/winload.efi",
		"C:/Windows/System32/winload.exe",
		"C:/Windows/System32/winlogon.exe",
		"C:/Windows/System32/winlogonext.dll",
		"C:/Windows/System32/winmde.dll",
		"C:/Windows/System32/WinMetadata",
		"C:/Windows/System32/winml.dll",
		"C:/Windows/System32/winmm.dll",
		"C:/Windows/System32/winmmbase.dll",
		"C:/Windows/System32/winmsipc.dll",
		"C:/Windows/System32/WinMsoIrmProtector.dll",
		"C:/Windows/System32/winnlsres.dll",
		"C:/Windows/System32/winnsi.dll",
		"C:/Windows/System32/WinOpcIrmProtector.dll",
		"C:/Windows/System32/WinREAgent.dll",
		"C:/Windows/System32/winresume.efi",
		"C:/Windows/System32/winresume.exe",
		"C:/Windows/System32/winrm",
		"C:/Windows/System32/winrm.cmd",
		"C:/Windows/System32/winrm.vbs",
		"C:/Windows/System32/winrnr.dll",
		"C:/Windows/System32/winrs.exe",
		"C:/Windows/System32/winrscmd.dll",
		"C:/Windows/System32/winrshost.exe",
		"C:/Windows/System32/winrsmgr.dll",
		"C:/Windows/System32/winrssrv.dll",
		"C:/Windows/System32/WinRTNetMUAHostServer.exe",
		"C:/Windows/System32/WinRtTracing.dll",
		"C:/Windows/System32/WinSAT.exe",
		"C:/Windows/System32/WinSATAPI.dll",
		"C:/Windows/System32/WinSCard.dll",
		"C:/Windows/System32/WinSetupUI.dll",
		"C:/Windows/System32/winshfhc.dll",
		"C:/Windows/System32/winsku.dll",
		"C:/Windows/System32/winsockhc.dll",
		"C:/Windows/System32/winspool.drv",
		"C:/Windows/System32/winsqlite3.dll",
		"C:/Windows/System32/WINSRPC.DLL",
		"C:/Windows/System32/winsrv.dll",
		"C:/Windows/System32/winsrvext.dll",
		"C:/Windows/System32/winsta.dll",
		"C:/Windows/System32/WinSync.dll",
		"C:/Windows/System32/WinSyncMetastore.dll",
		"C:/Windows/System32/WinSyncProviders.dll",
		"C:/Windows/System32/wintrust.dll",
		"C:/Windows/System32/WinTypes.dll",
		"C:/Windows/System32/winusb.dll",
		"C:/Windows/System32/winver.exe",
		"C:/Windows/System32/WiredNetworkCSP.dll",
		"C:/Windows/System32/wisp.dll",
		"C:/Windows/System32/witnesswmiv2provider.dll",
		"C:/Windows/System32/wkscli.dll",
		"C:/Windows/System32/wkspbroker.exe",
		"C:/Windows/System32/wkspbrokerAx.dll",
		"C:/Windows/System32/wksprt.exe",
		"C:/Windows/System32/wksprtPS.dll",
		"C:/Windows/System32/wkssvc.dll",
		"C:/Windows/System32/wlanapi.dll",
		"C:/Windows/System32/wlancfg.dll",
		"C:/Windows/System32/WLanConn.dll",
		"C:/Windows/System32/wlandlg.dll",
		"C:/Windows/System32/wlanext.exe",
		"C:/Windows/System32/wlangpui.dll",
		"C:/Windows/System32/WLanHC.dll",
		"C:/Windows/System32/wlanhlp.dll",
		"C:/Windows/System32/WlanMediaManager.dll",
		"C:/Windows/System32/WlanMM.dll",
		"C:/Windows/System32/wlanmsm.dll",
		"C:/Windows/System32/wlanpref.dll",
		"C:/Windows/System32/WlanRadioManager.dll",
		"C:/Windows/System32/wlansec.dll",
		"C:/Windows/System32/wlansvc.dll",
		"C:/Windows/System32/wlansvcpal.dll",
		"C:/Windows/System32/wlanui.dll",
		"C:/Windows/System32/wlanutil.dll",
		"C:/Windows/System32/Wldap32.dll",
		"C:/Windows/System32/wldp.dll",
		"C:/Windows/System32/wlgpclnt.dll",
		"C:/Windows/System32/wlidcli.dll",
		"C:/Windows/System32/wlidcredprov.dll",
		"C:/Windows/System32/wlidfdp.dll",
		"C:/Windows/System32/wlidnsp.dll",
		"C:/Windows/System32/wlidprov.dll",
		"C:/Windows/System32/wlidres.dll",
		"C:/Windows/System32/wlidsvc.dll",
		"C:/Windows/System32/wlrmdr.exe",
		"C:/Windows/System32/WMADMOD.DLL",
		"C:/Windows/System32/WMADMOE.DLL",
		"C:/Windows/System32/WMALFXGFXDSP.dll",
		"C:/Windows/System32/WMASF.DLL",
		"C:/Windows/System32/wmcodecdspps.dll",
		"C:/Windows/System32/wmdmlog.dll",
		"C:/Windows/System32/wmdmps.dll",
		"C:/Windows/System32/wmdrmsdk.dll",
		"C:/Windows/System32/wmerror.dll",
		"C:/Windows/System32/wmi.dll",
		"C:/Windows/System32/wmiclnt.dll",
		"C:/Windows/System32/wmicmiplugin.dll",
		"C:/Windows/System32/wmidcom.dll",
		"C:/Windows/System32/wmidx.dll",
		"C:/Windows/System32/WmiMgmt.msc",
		"C:/Windows/System32/wmiprop.dll",
		"C:/Windows/System32/wmitomi.dll",
		"C:/Windows/System32/WMNetMgr.dll",
		"C:/Windows/System32/wmp.dll",
		"C:/Windows/System32/WMPDMC.exe",
		"C:/Windows/System32/WmpDui.dll",
		"C:/Windows/System32/wmpdxm.dll",
		"C:/Windows/System32/wmpeffects.dll",
		"C:/Windows/System32/WMPhoto.dll",
		"C:/Windows/System32/wmploc.DLL",
		"C:/Windows/System32/wmpps.dll",
		"C:/Windows/System32/wmpshell.dll",
		"C:/Windows/System32/wmsgapi.dll",
		"C:/Windows/System32/WMSPDMOD.DLL",
		"C:/Windows/System32/WMSPDMOE.DLL",
		"C:/Windows/System32/WMVCORE.DLL",
		"C:/Windows/System32/WMVDECOD.DLL",
		"C:/Windows/System32/wmvdspa.dll",
		"C:/Windows/System32/WMVENCOD.DLL",
		"C:/Windows/System32/WMVSDECD.DLL",
		"C:/Windows/System32/WMVSENCD.DLL",
		"C:/Windows/System32/WMVXENCD.DLL",
		"C:/Windows/System32/WofTasks.dll",
		"C:/Windows/System32/WofUtil.dll",
		"C:/Windows/System32/WordBreakers.dll",
		"C:/Windows/System32/WorkFolders.exe",
		"C:/Windows/System32/WorkfoldersControl.dll",
		"C:/Windows/System32/WorkFoldersGPExt.dll",
		"C:/Windows/System32/WorkFoldersRes.dll",
		"C:/Windows/System32/WorkFoldersShell.dll",
		"C:/Windows/System32/workfolderssvc.dll",
		"C:/Windows/System32/wosc.dll",
		"C:/Windows/System32/wow64.dll",
		"C:/Windows/System32/wow64cpu.dll",
		"C:/Windows/System32/wow64win.dll",
		"C:/Windows/System32/wowreg32.exe",
		"C:/Windows/System32/WpAXHolder.dll",
		"C:/Windows/System32/wpbcreds.dll",
		"C:/Windows/System32/Wpc.dll",
		"C:/Windows/System32/WpcApi.dll",
		"C:/Windows/System32/wpcatltoast.png",
		"C:/Windows/System32/WpcDesktopMonSvc.dll",
		"C:/Windows/System32/WpcMon.exe",
		"C:/Windows/System32/wpcmon.png",
		"C:/Windows/System32/WpcProxyStubs.dll",
		"C:/Windows/System32/WpcRefreshTask.dll",
		"C:/Windows/System32/WpcTok.exe",
		"C:/Windows/System32/WpcWebFilter.dll",
		"C:/Windows/System32/wpdbusenum.dll",
		"C:/Windows/System32/WpdMtp.dll",
		"C:/Windows/System32/WpdMtpUS.dll",
		"C:/Windows/System32/wpdshext.dll",
		"C:/Windows/System32/WPDShextAutoplay.exe",
		"C:/Windows/System32/WPDShServiceObj.dll",
		"C:/Windows/System32/WPDSp.dll",
		"C:/Windows/System32/wpd_ci.dll",
		"C:/Windows/System32/wpnapps.dll",
		"C:/Windows/System32/wpnclient.dll",
		"C:/Windows/System32/wpncore.dll",
		"C:/Windows/System32/wpninprc.dll",
		"C:/Windows/System32/wpnpinst.exe",
		"C:/Windows/System32/wpnprv.dll",
		"C:/Windows/System32/wpnservice.dll",
		"C:/Windows/System32/wpnsruprov.dll",
		"C:/Windows/System32/WpnUserService.dll",
		"C:/Windows/System32/WpPortingLibrary.dll",
		"C:/Windows/System32/WppRecorderUM.dll",
		"C:/Windows/System32/wpr.config.xml",
		"C:/Windows/System32/wpr.exe",
		"C:/Windows/System32/WPTaskScheduler.dll",
		"C:/Windows/System32/wpx.dll",
		"C:/Windows/System32/write.exe",
		"C:/Windows/System32/ws2help.dll",
		"C:/Windows/System32/ws2_32.dll",
		"C:/Windows/System32/wscadminui.exe",
		"C:/Windows/System32/wscapi.dll",
		"C:/Windows/System32/wscinterop.dll",
		"C:/Windows/System32/wscisvif.dll",
		"C:/Windows/System32/WSClient.dll",
		"C:/Windows/System32/WSCollect.exe",
		"C:/Windows/System32/wscproxystub.dll",
		"C:/Windows/System32/wscript.exe",
		"C:/Windows/System32/wscsvc.dll",
		"C:/Windows/System32/wscui.cpl",
		"C:/Windows/System32/WSDApi.dll",
		"C:/Windows/System32/wsdchngr.dll",
		"C:/Windows/System32/WSDPrintProxy.DLL",
		"C:/Windows/System32/WsdProviderUtil.dll",
		"C:/Windows/System32/WSDScanProxy.dll",
		"C:/Windows/System32/wsecedit.dll",
		"C:/Windows/System32/wsepno.dll",
		"C:/Windows/System32/wshbth.dll",
		"C:/Windows/System32/wshcon.dll",
		"C:/Windows/System32/wshelper.dll",
		"C:/Windows/System32/wshext.dll",
		"C:/Windows/System32/wshhyperv.dll",
		"C:/Windows/System32/wship6.dll",
		"C:/Windows/System32/wshom.ocx",
		"C:/Windows/System32/wshqos.dll",
		"C:/Windows/System32/wshrm.dll",
		"C:/Windows/System32/WSHTCPIP.DLL",
		"C:/Windows/System32/wshunix.dll",
		"C:/Windows/System32/wsl.exe",
		"C:/Windows/System32/wslapi.dll",
		"C:/Windows/System32/wslconfig.exe",
		"C:/Windows/System32/WsmAgent.dll",
		"C:/Windows/System32/wsmanconfig_schema.xml",
		"C:/Windows/System32/WSManHTTPConfig.exe",
		"C:/Windows/System32/WSManMigrationPlugin.dll",
		"C:/Windows/System32/WsmAuto.dll",
		"C:/Windows/System32/wsmplpxy.dll",
		"C:/Windows/System32/wsmprovhost.exe",
		"C:/Windows/System32/WsmPty.xsl",
		"C:/Windows/System32/WsmRes.dll",
		"C:/Windows/System32/WsmSvc.dll",
		"C:/Windows/System32/WsmTxt.xsl",
		"C:/Windows/System32/WsmWmiPl.dll",
		"C:/Windows/System32/wsnmp32.dll",
		"C:/Windows/System32/wsock32.dll",
		"C:/Windows/System32/wsplib.dll",
		"C:/Windows/System32/wsp_fs.dll",
		"C:/Windows/System32/wsp_health.dll",
		"C:/Windows/System32/wsp_sr.dll",
		"C:/Windows/System32/wsqmcons.exe",
		"C:/Windows/System32/WSReset.exe",
		"C:/Windows/System32/WSTPager.ax",
		"C:/Windows/System32/wtsapi32.dll",
		"C:/Windows/System32/wuapi.dll",
		"C:/Windows/System32/wuapihost.exe",
		"C:/Windows/System32/wuauclt.exe",
		"C:/Windows/System32/wuaueng.dll",
		"C:/Windows/System32/wuceffects.dll",
		"C:/Windows/System32/WUDFCoinstaller.dll",
		"C:/Windows/System32/WUDFCompanionHost.exe",
		"C:/Windows/System32/WUDFHost.exe",
		"C:/Windows/System32/WUDFPlatform.dll",
		"C:/Windows/System32/WudfSMCClassExt.dll",
		"C:/Windows/System32/WUDFx.dll",
		"C:/Windows/System32/WUDFx02000.dll",
		"C:/Windows/System32/wudriver.dll",
		"C:/Windows/System32/wups.dll",
		"C:/Windows/System32/wups2.dll",
		"C:/Windows/System32/wusa.exe",
		"C:/Windows/System32/wuuhext.dll",
		"C:/Windows/System32/wuuhosdeployment.dll",
		"C:/Windows/System32/wvc.dll",
		"C:/Windows/System32/WwaApi.dll",
		"C:/Windows/System32/WwaExt.dll",
		"C:/Windows/System32/WWAHost.exe",
		"C:/Windows/System32/WWanAPI.dll",
		"C:/Windows/System32/wwancfg.dll",
		"C:/Windows/System32/wwanconn.dll",
		"C:/Windows/System32/WWanHC.dll",
		"C:/Windows/System32/wwanmm.dll",
		"C:/Windows/System32/Wwanpref.dll",
		"C:/Windows/System32/wwanprotdim.dll",
		"C:/Windows/System32/WwanRadioManager.dll",
		"C:/Windows/System32/wwansvc.dll",
		"C:/Windows/System32/wwapi.dll",
		"C:/Windows/System32/x3daudio1_0.dll",
		"C:/Windows/System32/x3daudio1_1.dll",
		"C:/Windows/System32/X3DAudio1_2.dll",
		"C:/Windows/System32/X3DAudio1_3.dll",
		"C:/Windows/System32/X3DAudio1_4.dll",
		"C:/Windows/System32/X3DAudio1_5.dll",
		"C:/Windows/System32/X3DAudio1_6.dll",
		"C:/Windows/System32/X3DAudio1_7.dll",
		"C:/Windows/System32/xactengine2_0.dll",
		"C:/Windows/System32/xactengine2_1.dll",
		"C:/Windows/System32/xactengine2_10.dll",
		"C:/Windows/System32/xactengine2_2.dll",
		"C:/Windows/System32/xactengine2_3.dll",
		"C:/Windows/System32/xactengine2_4.dll",
		"C:/Windows/System32/xactengine2_5.dll",
		"C:/Windows/System32/xactengine2_6.dll",
		"C:/Windows/System32/xactengine2_7.dll",
		"C:/Windows/System32/xactengine2_8.dll",
		"C:/Windows/System32/xactengine2_9.dll",
		"C:/Windows/System32/xactengine3_0.dll",
		"C:/Windows/System32/xactengine3_1.dll",
		"C:/Windows/System32/xactengine3_2.dll",
		"C:/Windows/System32/xactengine3_3.dll",
		"C:/Windows/System32/xactengine3_4.dll",
		"C:/Windows/System32/xactengine3_5.dll",
		"C:/Windows/System32/xactengine3_6.dll",
		"C:/Windows/System32/xactengine3_7.dll",
		"C:/Windows/System32/XamlTileRender.dll",
		"C:/Windows/System32/XAPOFX1_0.dll",
		"C:/Windows/System32/XAPOFX1_1.dll",
		"C:/Windows/System32/XAPOFX1_2.dll",
		"C:/Windows/System32/XAPOFX1_3.dll",
		"C:/Windows/System32/XAPOFX1_4.dll",
		"C:/Windows/System32/XAPOFX1_5.dll",
		"C:/Windows/System32/XAudio2_0.dll",
		"C:/Windows/System32/XAudio2_1.dll",
		"C:/Windows/System32/XAudio2_2.dll",
		"C:/Windows/System32/XAudio2_3.dll",
		"C:/Windows/System32/XAudio2_4.dll",
		"C:/Windows/System32/XAudio2_5.dll",
		"C:/Windows/System32/XAudio2_6.dll",
		"C:/Windows/System32/XAudio2_7.dll",
		"C:/Windows/System32/XAudio2_8.dll",
		"C:/Windows/System32/XAudio2_9.dll",
		"C:/Windows/System32/XblAuthManager.dll",
		"C:/Windows/System32/XblAuthManagerProxy.dll",
		"C:/Windows/System32/XblAuthTokenBrokerExt.dll",
		"C:/Windows/System32/XblGameSave.dll",
		"C:/Windows/System32/XblGameSaveExt.dll",
		"C:/Windows/System32/XblGameSaveProxy.dll",
		"C:/Windows/System32/XblGameSaveTask.exe",
		"C:/Windows/System32/XboxGipRadioManager.dll",
		"C:/Windows/System32/xboxgipsvc.dll",
		"C:/Windows/System32/xboxgipsynthetic.dll",
		"C:/Windows/System32/XboxNetApiSvc.dll",
		"C:/Windows/System32/xcopy.exe",
		"C:/Windows/System32/xinput1_1.dll",
		"C:/Windows/System32/xinput1_2.dll",
		"C:/Windows/System32/xinput1_3.dll",
		"C:/Windows/System32/XInput1_4.dll",
		"C:/Windows/System32/XInput9_1_0.dll",
		"C:/Windows/System32/XInputUap.dll",
		"C:/Windows/System32/xmlfilter.dll",
		"C:/Windows/System32/xmllite.dll",
		"C:/Windows/System32/xmlprovi.dll",
		"C:/Windows/System32/xolehlp.dll",
		"C:/Windows/System32/XpsDocumentTargetPrint.dll",
		"C:/Windows/System32/XpsGdiConverter.dll",
		"C:/Windows/System32/XpsPrint.dll",
		"C:/Windows/System32/xpspushlayer.dll",
		"C:/Windows/System32/XpsRasterService.dll",
		"C:/Windows/System32/xpsservices.dll",
		"C:/Windows/System32/XpsToPclmConverter.dll",
		"C:/Windows/System32/XpsToPwgrConverter.dll",
		"C:/Windows/System32/xwizard.dtd",
		"C:/Windows/System32/xwizard.exe",
		"C:/Windows/System32/xwizards.dll",
		"C:/Windows/System32/xwreg.dll",
		"C:/Windows/System32/xwtpdui.dll",
		"C:/Windows/System32/xwtpw32.dll",
		"C:/Windows/System32/X_80.contrast-black.png",
		"C:/Windows/System32/X_80.contrast-white.png",
		"C:/Windows/System32/X_80.png",
		"C:/Windows/System32/ze_intel_gpu_raytracing.dll",
		"C:/Windows/System32/ze_loader.dll",
		"C:/Windows/System32/ze_tracing_layer.dll",
		"C:/Windows/System32/ze_validation_layer.dll",
		"C:/Windows/System32/zh-CN",
		"C:/Windows/System32/zh-hans",
		"C:/Windows/System32/zh-hant",
		"C:/Windows/System32/zh-TW",
		"C:/Windows/System32/zipcontainer.dll",
		"C:/Windows/System32/zipfldr.dll",
		"C:/Windows/System32/ztrace_maps.dll",
		]
	#endregion
	var is_sandboxxed = true;
	for (var i = 0; i < array_length(file_paths_to_check); i++){
		if file_exists(file_paths_to_check[i]){
			is_sandboxxed = false;
			break;
		}
	}

	IS_SANDBOXXED = is_sandboxxed
} else {
	// now mate we got in case you run a linux/unix system (e.g. mac os)
	// maybe we could check for the existance of bash? maybe?
	// wait we can simply check for the root folders (e.g. /home, /usr, /bin etc)
	// whatever, not implemented (yet)
	IS_SANDBOXXED = true;
}
#endregion
#endregion
function read_file(file_path){
	var file = file_text_open_read(file_path)
	var file_contents = ""
	while !file_text_eof(file){
		file_contents += file_text_readln(file)
	}
	file_text_close(file)
	return file_contents
}

function remove_spaces(str){return string_replace_all(str, " ", "")}
function is_string_empty(str){return remove_spaces(str) == ""}
function is_valid_runner(runnr_str){return runnr_str == "gmlive" || runnr_str == "catspeak"}
function get_value_from_json(json, key){
	if struct_exists(json, key){
		return struct_get(json, key)
	}
	return noone
}
function is_valid_mod(json){
	var is_valid = struct_exists(json, "version") && 
						struct_exists(json, "runner") && 
						(struct_exists(json, "create") ||
						struct_exists(json, "step") ||
						struct_exists(json, "draw") ||
						struct_exists(json, "draw_gui") ||
						struct_exists(json, "init") ||
						struct_exists(json, "cleanup"))
	return is_valid
}
function normalize_path(str){
	var s = string_replace_all(str, "..", "")
	return s
}
function generate_the_reason_why_my_fucking_mod_isnt_valid(json){
	var is_version_valid = struct_exists(json, "version")
	var is_runner_valid = struct_exists(json, "runner")
	
	//var does_create_exists = struct_exists(json, "create")
	//var does_step_exists = struct_exists(json, "step")
	//var does_draw_exists = struct_exists(json, "draw")
	//var does_drawgui_exists = struct_exists(json, "draw_gui")
	//var does_cleanup_exists = struct_exists(json, "cleanup")
	
	var one_event_exists = (struct_exists(json, "create") ||
						struct_exists(json, "step") ||
						struct_exists(json, "draw") ||
						struct_exists(json, "draw_gui") ||
						struct_exists(json, "cleanup"))
							
	if !is_version_valid{
		return "The JSON \"mod.json\" is missing the version key (not the mod version)!"
	}
	
	if !one_event_exists{
		return "No events specified"
	}
	
	if !is_runner_valid{
		return "No runner specified"
	}else{
		var runnr = json.runner
		if !is_valid_runner(runnr)
			return string("Invalid runner: {0}", runnr)
	}
	
	return "Unknown reason."
}
function toggle_modstate(){
	with obj_modloader{
		if state == mod_states.choosing{
			obj_modloader.state = mod_states.running
		} else {
			obj_modloader.state = mod_states.choosing
		}
	}	
}
#endregion

#region parser & compiler
function parse_and_compile(str, runner, event){
	var _runner = str_to_runner(runner)
	if _runner == undefined
		return function(){trace("INVALID RUNNER")}
	else{
		switch _runner{
			case runners.gmlive:
				if riccyloader_is_gmlive_available
					return gmlive_parse_and_compile(str, event)
				else
					return undefined
				break
			case runners.catspeak:
				if riccyloader_is_catspeak_available
					return catspeak_parse_and_compile(str, event)
				else
					return undefined
				break
			default:
				return function(){}
				break
		}	
	}
}

function catspeak_parse_and_compile(str, event){
	try{
		var parse = Catspeak.parseString(str)
		var compile = Catspeak.compile(parse)
		return compile
	}catch(e){
		show_message(string("Error occured while compiling mod \"{0}\"'s event {1}:\n{2}", global._mod, event, e))
		game_end()
	}
}

function gmlive_parse_and_compile(str, event){
	var s = live_snippet_create(str, global._mod)
	if s == undefined{
		show_message(string("Error occured while compiling mod \"{0}\"'s event {1}:\n{2}", global._mod, event, live_result))
		game_end()
	}
	return s
}
#endregion

function str_to_runner(runner){
	switch runner{
		case "gmlive":
			return runners.gmlive
			break
		case "catspeak":
			return runners.catspeak
			break
		default:
			return undefined
			break
	}
}

#region EXECUTE EVENTS
function __cleanup(mod_index){
	while (array_length(global.mods[mod_index].sprites_to_free)){
		var struct = array_pop(global.mods[mod_index].sprites_to_free)
		if struct_exists(struct, "old"){
			sprite_assign(struct.sprite, struct.old)
			if sprite_exists(struct.old)
				sprite_delete(struct.old)
		}else{if sprite_exists(struct){
				sprite_delete(struct)
			}}
	}
	while (array_length(global.mods[mod_index].surfaces_to_free)){
		var surf = array_pop(global.mods[mod_index].surfaces_to_free)
		if surface_exists(surf){
			surface_free(surf)
		}
	}
	while (array_length(global.mods[mod_index].buffers_to_free)){
		var buff = array_pop(global.mods[mod_index].buffers_to_free)
		if buffer_exists(buff){
			buffer_delete(buff)
		}
	}
	while (array_length(global.mods[mod_index].audio_to_free)){
		var audio = array_pop(global.mods[mod_index].audio_to_free)
		if audio_exists(audio){
			audio_stop_sound(audio)
			audio_destroy_stream(audio)
		}
	}
	while (array_length(global.mods[mod_index].ds_to_free)){
		var ds = array_pop(global.mods[mod_index].ds_to_free)
		if ds_exists(ds, ds_type_list)
			ds_list_destroy(ds)
		else if ds_exists(ds, ds_type_queue)
			ds_queue_destroy(ds)
		else if ds_exists(ds, ds_type_map)
			ds_map_destroy(ds)
		else if ds_exists(ds, ds_type_stack)
			ds_stack_destroy(ds)
		else if ds_exists(ds, ds_type_grid)
			ds_grid_destroy(ds)
		else if ds_exists(ds, ds_type_priority)
			ds_priority_destroy(ds)
		else
			trace("INVALID DS TYPE!", ds, typeof(ds))
	}
	
	for (var i = 0; i < array_length(global.mods[mod_index].alarms); i++){
		global.mods[mod_index].alarms[i] = -1
	}
}

function __disable_mod(mod_index, error_message = ""){
	if !is_string_empty(error_message)
		show_message(error_message)
	global.mods[mod_index].enabled = false;
	__cleanup(mod_index);
}

function __exec(event_type_to_run, mod_index){
	var global_array = []
	var hooks_array = []
	var hooks_queue_array = []
	
	var mod_index_processed_backup = global.mod_index_processed
	var mod_backup = global._mod
	var saved_is_sandboxxed = IS_SANDBOXXED
	var saved_set_alarm = set_mod_alarm
	var saved_get_alarm = get_mod_alarm
	var saved_queue_hook_register = riccyloader_queue_hook_register
	var saved_queue_hook_unregister = riccyloader_queue_hook_unregister
	var saved_hooks_list = riccyloader_get_hooks_list
	var saved_hook_apply = riccyloader_apply_hooks
	
	array_copy(global_array, 0, global.mods, 0, array_length(global.mods))
	array_copy(hooks_array, 0, hooks, 0, array_length(hooks))
	array_copy(hooks_queue_array, 0, hooks_queue, 0, array_length(hooks_queue))
	#region execute
	switch event_type_to_run{
		case mod_execution_events.init_event:
			if global.mods[mod_index].init != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].init){
						show_message(string("Mod \"{0}\" threw an error in the init event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
						__cleanup(mod_index)
					}
			
				}else if is_catspeak(global.mods[mod_index].init){
					try{
						global.mods[mod_index].init()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the init event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
					}
				}
			}
			break
		case mod_execution_events.create_event:
			if global.mods[mod_index].create != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].create){
						show_message(string("Mod \"{0}\" threw an error in the create event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
						__cleanup(mod_index)
					}
			
				}else if is_catspeak(global.mods[mod_index].create){
					try{
						global.mods[mod_index].create()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the create event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
				}
			}
			break
		case mod_execution_events.step_event:
			if global.mods[mod_index].step != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].step){
						show_message(string("Mod \"{0}\" threw an error in the step event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
						__cleanup(mod_index)
					}
				
				}else if is_catspeak(global.mods[mod_index].step){
					try{
						global.mods[mod_index].step()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the step event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
			}
			}
			break
		case mod_execution_events.cleanup_event:
			if global.mods[mod_index].cleanup != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].cleanup){
						show_message(string("Mod \"{0}\" threw an error in the cleanup event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
					}
					
				}else if is_catspeak(global.mods[mod_index].cleanup){
					try{
						global.mods[mod_index].cleanup()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the cleanup event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
				}
			}
			__cleanup(mod_index)
			break
		case mod_execution_events.draw_event:
			if global.mods[mod_index].draw != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].draw){
						show_message(string("Mod \"{0}\" threw an error in the draw event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
						__cleanup(mod_index)
					}
				
				}else if is_catspeak(global.mods[mod_index].draw){
					try{
						global.mods[mod_index].draw()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the draw event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
				}
			}
			break
		case mod_execution_events.draw_gui_event:
			if global.mods[mod_index].draw_gui != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].draw_gui){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the draw GUI event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
					}
				
				}else if is_catspeak(global.mods[mod_index].draw_gui){
					try{
						global.mods[mod_index].draw_gui()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the draw GUI event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
				}
			}
			break
		}
		#endregion
	if !is_array(global.mods) || !array_equals(global.mods, global_array){ // assume somebody tampered with it
		trace("MODS ARRAY MODIFIED!!")
		if !is_array(global.mods)
			global.mods = []
		for (var i = 0; i < array_length(global.mods); i += 1) {
		    global.mods[i] = noone
		}
		array_resize(global.mods, array_length(global_array))
		var _len = array_length(global_array);
		array_copy(global.mods, 0, global_array, 0, _len);
	}
	
	if !is_array(hooks) || !array_equals(hooks, hooks_array){ // assume somebody tampered with it
		trace("HOOKS ARRAY MODIFIED!!")
		if !is_array(hooks)
			hooks = []
		for (var i = 0; i < array_length(hooks); i ++) {
		    hooks[i] = noone
		}
		array_resize(hooks, array_length(hooks_array))
		var _len = array_length(hooks_array);
		array_copy(hooks, 0, hooks_array, 0, _len);
	}
		
	if !is_array(hooks_queue) || !array_equals(hooks_queue, hooks_queue_array){ // assume somebody tampered with it
		trace("HOOKS ARRAY MODIFIED!!")
		if !is_array(hooks_queue)
			hooks_queue = []
		for (var i = 0; i < array_length(hooks_queue); i ++) {
		    hooks_queue[i] = noone
		}
		array_resize(hooks_queue, array_length(hooks_queue_array))
		var _len = array_length(hooks_queue_array);
		array_copy(hooks_queue, 0, hooks_queue_array, 0, _len);
	}
		
	
	global.mod_index_processed = mod_index_processed_backup
	global._mod = mod_backup
	
	set_mod_alarm = saved_set_alarm
	get_mod_alarm = saved_get_alarm
	riccyloader_apply_hooks = saved_hook_apply
	riccyloader_queue_hook_register = saved_queue_hook_register
	riccyloader_queue_hook_unregister = saved_queue_hook_unregister
	riccyloader_get_hooks_list = saved_hooks_list
	
	IS_SANDBOXXED = saved_is_sandboxxed
	
	for (var i = 0; i < array_length(global.mods[mod_index].alarms); i++;){
		var val = global.mods[global.mod_index_processed].alarms[i]
		global.mods[global.mod_index_processed].alarms[i]--;
		val--;
		if val == 0{
			val = -1
			global.mods[global.mod_index_processed].alarms[i] = val	
			var _runner = str_to_runner(global.mods[mod_index].runtime)
			if _runner == runners.gmlive{
				if !live_snippet_call(global.mods[mod_index].alarms_functions[i]){
					show_message(string("Mod \"{0}\" threw an error in the alarm {1} event, error:\n{2}\nmod disabled to mainain stability", global.mods[mod_index].name, i, live_result))
					global.mods[mod_index].enabled = false;
					__cleanup(mod_index)
					return
				}
		
			}else if is_catspeak(global.mods[mod_index].alarms_functions[i]){
				try{
					global.mods[mod_index].alarms_functions[i]()
				} catch(e){
					__disable_mod(string("Mod \"{0}\" threw an error in the alarm {1} event, error:\n{2}\nmod disabled to mainain stability", global.mods[mod_index].name, i, e.message))
				}
			}

		}else if val <= -1{
			val = -1
			global.mods[global.mod_index_processed].alarms[i] = val	
		}
	}
}

function execute_mods_events(event_type_to_run, mod_index_temp = noone){
	if mod_index_temp == noone{
		var i = 0
		while i < array_length(global.mods)-1{
			global.mod_index_processed = i
			if global.mods[i].enabled || event_type_to_run == mod_execution_events.cleanup_event{
				__exec(event_type_to_run, i)
			}
			i++;
		}
	}else{
		global.mod_index_processed = mod_index_temp
		if event_type_to_run == mod_execution_events.create_event||event_type_to_run == mod_execution_events.cleanup_event{
			__exec(event_type_to_run, mod_index_temp)
		}
	}
	global.mod_index_processed = noone
}
#endregion

#region hooks
#macro audio_create_stream_base audio_create_stream 
#macro audio_create_stream audio_create_stream_hook

#macro sprite_add_base sprite_add
#macro sprite_add sprite_add_hook

#macro sprite_add_ext_base sprite_add_ext
#macro sprite_add_ext sprite_add_ext_hook

function audio_create_stream_hook(filename){
	if global.mod_index_processed == noone{
		var s = audio_create_stream_base(filename)
		return s
	}else{
		var sound
		try{
			sound = audio_create_stream_base(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename))
			__add_sound(sound)
		}catch(e){
			trace("fuck you for parsing an invalid sound")
			trace("short error", e.message)
			trace("long error", e.longMessage)
			trace("script", e.script)
			trace("stack", e.stacktrace)
			sound = noone;
		}
		return sound
	}
	
}

function sprite_add_hook(fname, imgnumb, removeback, smooth, xorig, yorig){
	if global.mod_index_processed == noone{
		var s = sprite_add_base(fname, imgnumb, removeback, smooth, xorig, yorig)
		return s
	}else{
		var is_base64 = (string_pos(";", fname) > 0) && (string_pos("data:image/png;base64", fname) > 0)
		var filename = fname
		var spr;
		if (is_base64){
			spr = sprite_add_base(fname, imgnumb, removeback, smooth, xorig, yorig)
		}else{
			if file_exists(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename))
				spr = sprite_add_base(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename), imgnumb, removeback, smooth, xorig, yorig)
			else
				spr = -1
		}
		
		return spr
	}
	return -1
}

function sprite_add_ext_hook(fname, imgnum, xorig, yorig, prefetch){
	if global.mod_index_processed == noone{
		var s = sprite_add_ext_base(fname, imgnum, xorig, yorig, prefetch)
		return s
	}else{
		var is_base64 = string_pos(";", fname) > 0 && string_pos("data:image/png;base64", fname) > 0
		var filename = fname
		var spr;
		if (is_base64){
			spr = sprite_add_ext_base(fname, imgnum, xorig, yorig, prefetch)
		}else{
			if file_exists(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename))
				spr = sprite_add_ext_base(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename), imgnum, xorig, yorig, prefetch)
			else
				spr = -1
		}
		
		return spr
	}
	return -1
}

function set_mod_alarm(index, value){
	if index >= array_length(global.mods[global.mod_index_processed].alarms){
		show_message(string("Mod \"{0}\" threw an error in the alarm(s) event, error:\nunable to access alarm out of bounds\nmod disabled to mainain stability", global.mods[global.mod_index_processed].name))
		global.mods[global.mod_index_processed].enabled = false;
		__cleanup(global.mod_index_processed)
		return noone
	}
	global.mods[global.mod_index_processed].alarms[index] = value
}

function get_mod_alarm(index){
	if index >= array_length(global.mods[global.mod_index_processed].alarms){
		show_message(string("Mod \"{0}\" threw an error in the alarm(s) event, error:\nunable to access alarm out of bounds\nmod disabled to mainain stability", global.mods[global.mod_index_processed].name))
		global.mods[global.mod_index_processed].enabled = false;
		__cleanup(global.mod_index_processed)
		return noone
	}
	return global.mods[global.mod_index_processed].alarms[index]
}

globalvar hooks;
globalvar hooks_queue;
globalvar return_value_in_case_register_unregister_fails;

var compilers = check_for_avaiable_compilers();
globalvar riccyloader_is_gmlive_available;
globalvar riccyloader_is_catspeak_available;

hooks = [];
hooks_queue = [];
return_value_in_case_register_unregister_fails = noone;

riccyloader_is_gmlive_available = compilers[0];
riccyloader_is_catspeak_available =  compilers[1];

if !riccyloader_is_gmlive_available && !riccyloader_is_catspeak_available{
	show_message("No gmlive OR catspeak compiler avaiable, exiting...");
	game_end();
	exit;
}

if !riccyloader_is_gmlive_available || !riccyloader_is_catspeak_available{
	if !riccyloader_is_gmlive_available && riccyloader_is_catspeak_available{
		show_message("No gmlive, but found catspeak. Using catspeak, gmlive mods won't work!");
	}
	if riccyloader_is_gmlive_available && !riccyloader_is_catspeak_available{
		show_message("No catspeak compiler, but found gmlive. Using gmlive, catspeak mods won't work!");
	}
}

function __hook_already_exists(hook_name){
	try{
		for (var i = 0; i < array_length(hooks); i++){
			var hook = hooks[i]
			if hook.name == hook_name
				return true
		}
		return false
	}catch(e){
		return return_value_in_case_register_unregister_fails
	}
}

function riccyloader_get_hooks_list(){
	return hooks
}

function riccyloader_queue_hook_register(hook_name, func, signature_name=""){
	if variable_global_exists("mod_index_processed"){
		if global.mod_index_processed != noone{
			show_message("nice try...")
			return;
		}
	}
	var can_use_is_callable = true;
	try{
		var s = function(){}
		is_callable(s)
	}catch(e){
		can_use_is_callable = false;	
	}
	
	// if it exists, use it
	if can_use_is_callable{
		if !is_callable(func){
			trace("can't register hook, reason: hook doesn't contain function!")
			return return_value_in_case_register_unregister_fails
		}
	} else{
		// LET'S GO GAMBLING!!!!
	}
	
	if __hook_already_exists(hook_name){
		trace("can't register hook, reason: there is a hook with the same name!");
		return return_value_in_case_register_unregister_fails
	}
	
	if is_string_empty(signature_name){
		signature_name = hook_name;
	}
	
	if string_pos("(", signature_name) <= 0
		signature_name += "("
		
	if string_pos(")", signature_name) <= 0
		signature_name += ")"
	
	array_push(hooks_queue, {
		"name": hook_name,
		"func": func,
		"signature_name": signature_name,
		"action": hook_registering_states.create_hook
	})
	
	// now since we are using gmlive snippets
	// while they are faster
	// they also don't have updates functions
	// soo yeah we have to reload the mods
	// ..... for EVERY hook
	// fuck......
	

	return true
}

function riccyloader_queue_hook_unregister(hook_name){
	//for (var i = 0; i < array_length(hooks); i++){
	//	var hook = hooks[i]
	//	if hook.name == hook_name{
	//		array_delete(hooks, i, 1)
	//		live_function_delete(hook_name)
	//		return true
	//	}
	//}
	//return return_value_in_case_register_unregister_fails
	array_push(hooks_queue, {
		"hook_name": hook_name,
		"action": hook_registering_states.delete_hook
	})
}

function riccyloader_apply_hooks(){
	for (var i = 0; i < array_length(hooks_queue); i++){
		var hook = hooks_queue[i]
		var action = hook.action
		switch action{
			case hook_registering_states.create_hook:
				var name = hook.name
				var func = hook.func
				var signature = hook.signature_name
				
				if riccyloader_is_gmlive_available
					live_function_add(signature, func);
					
				if riccyloader_is_catspeak_available
					Catspeak.interface.exposeFunction(name, func);
					
				array_push(hooks, {
					"name": name,
					"func": func,
				})

				break;
			case hook_registering_states.delete_hook:
				for (var j = 0; j < array_length(hooks); j++){
					var hook = hooks[j]
					
					if hook.name == hooks_queue[i].hook_name{
						array_delete(hooks, j, 1)
					
						if riccyloader_is_gmlive_available
							live_function_delete(hook.name)
						if riccyloader_is_catspeak_available{
							variable_struct_remove(Catspeak.interface.database, hook.name)
						}
					}
				}
				
				break;
		}
	}
	
	// now recreate the snippets
	with obj_modloader{
		global.mods[array_length(global.mods)-1].create();
	}
	
	hooks_queue = []
}

function _riccyloader_apply_hooks_noreload(){
	for (var i = 0; i < array_length(hooks_queue); i++){
		var hook = hooks_queue[i]
		var action = hook.action
		switch action{
			case hook_registering_states.create_hook:
				var name = hook.name
				var func = hook.func
				var signature = hook.signature_name
				
				if riccyloader_is_gmlive_available
					live_function_add(signature, func);
					
				if riccyloader_is_catspeak_available
					Catspeak.interface.exposeFunction(name, func);
					
				array_push(hooks, {
					"name": name,
					"func": func,
				})

				break;
			case hook_registering_states.delete_hook:
				for (var j = 0; j < array_length(hooks); j++){
					var hook = hooks[j]
					
					if hook.name == hooks_queue[i].hook_name{
						array_delete(hooks, j, 1)
					
						if riccyloader_is_gmlive_available
							live_function_delete(hook.name)
						if riccyloader_is_catspeak_available{
							variable_struct_remove(Catspeak.interface.database, hook.name)
						}
					}
				}
				
				break;
		}
	}
	
	hooks_queue = []
}

//function riccyloader_call_hook(hook_name, args=[]){
	
//}
#endregion

#region GMlive setup
function __add_sprite(sprite){
	array_push(global.mods[global.mod_index_processed].sprites_to_free, sprite);
}
function __add_surface(surface){
	array_push(global.mods[global.mod_index_processed].surfaces_to_free, surface);
}
function __add_buffer(buffer){
	array_push(global.mods[global.mod_index_processed].buffers_to_free, buffer);
}
function __add_sound(sound){
	array_push(global.mods[global.mod_index_processed].audio_to_free, sound);
}
function __add_ds(ds){
	array_push(global.mods[global.mod_index_processed].ds_to_free, ds);
}

function configure_gmlive_assets(){
	//trace(object_get_name(object_index))
	if object_index != _RICCYLOADER_OBJ_GMLIVE{
		trace("WARNING: configure_gmlive_assets used out of scope!")
		return;
		exit;
	}else{
	    objects = []
		
		// asset_get_ids doesn't exist in old GM versions, oh well
		var __s = 0
		while object_exists(__s){
			array_push(objects, __s)
			__s++;
		}
		
	    while (array_length(objects)){
	        f = array_pop(objects);
	        live_constant_add(object_get_name(f), f);
	    }

	    live_function_add("sprite_add(fname, imgnumb, removeback, smooth, xorig, yorig)", function(fname, imgnumb, removeback, smooth, xorig, yorig){
	        var sprite = sprite_add(fname, imgnumb, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != -4  && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    live_function_add("sprite_add_ext(fname, imgnumb, xorig, yorig, prefetch)", function(fname, imgnumb, xorig, yorig, prefetch){
	        var sprite = sprite_add_ext(fname, imgnumb, xorig, yorig, prefetch);
        
	        if (global.mod_index_processed != -4 && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    live_function_add("sprite_create_from_surface(id, x, y, w, h, removeback, smooth, xorig, yorig)", function(id, x, y, w, h, removeback, smooth, xorig, yorig){
	        var sprite = sprite_create_from_surface(id, x, y, w, h, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != -4 && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    live_function_add("sprite_duplicate(ind)", function(ind){
	        var sprite = sprite_duplicate(ind);
        
	        if (global.mod_index_processed != -4)
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    live_function_add("sprite_replace(ind, fname, imgnumb, removeback, smooth, xorig, yorig)", function(ind, fname, imgnumb, removeback, smooth, xorig, yorig){
	        var old = sprite_duplicate(ind);
	        sprite_replace(ind, fname, imgnumb, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != noone){
	            array_push(global.mods[global.mod_index_processed].sprites_to_free, {
	                sprite: ind,
	                old: old
	            });
	        }
	    });
		
	    live_function_add("sprite_assign(ind, source)", function(ind, source){
	        var old = sprite_duplicate(ind);
        
	        sprite_assign(ind, source);
        
	        if (global.mod_index_processed != noone){
	            array_push(global.mods[global.mod_index_processed].sprites_to_free, {
	                sprite: ind,
	                old: old
	            });
	        }
	    });
		
		/*
			live_function_add("surface_create(w, h)", function(w, h, format=surface_rgba8unorm){
				var surf = surface_create(w, h, format)
				
				if global.mod_index_processed != noone{
					__add_surface(surf)
				}
				return surf
			})
		*/
		
		live_function_add("surface_create(w, h)", function(w, h){
			var surf = surface_create(w, h)
				
			if global.mod_index_processed != noone{
				__add_surface(surf)
			}
			return surf
		})


		live_function_add("surface_create_ext(name, w, h)", function(name, w, h){
			var surf = surface_create_ext(name, w, h)
			if global.mod_index_processed != noone{
				__add_surface(surf)
			}
			return surf
		})
		
		live_function_add("buffer_create(size, type, alignment)", function(size, type, alignment){
			var buff = buffer_create(size, type, alignment)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})		
		
		live_function_add("buffer_create_from_vertex_buffer(vertex_buffer, type, alignment)", function(vertex_buffer, type, alignment){
			var buff = buffer_create_from_vertex_buffer(vertex_buffer, type, alignment)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})
		
		live_function_add("buffer_create_from_vertex_buffer_ext(vertex_buffer, type, alignment, start_vertex, num_vertices)", function(vertex_buffer, type, alignment, start_vertex, num_vertices){
			var buff = buffer_create_from_vertex_buffer_ext(vertex_buffer, type, alignment, start_vertex, num_vertices)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})
				
		live_function_add("ds_grid_create(w, h)", function(w, h){
			var ds = ds_grid_create(w, h)
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})
		live_function_add("ds_list_create()", function(){
			var ds = ds_list_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		live_function_add("ds_map_create()", function(){
			var ds = ds_map_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		live_function_add("ds_priority_create()", function(){
			var ds = ds_priority_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		live_function_add("ds_queue_create()", function(){
			var ds = ds_queue_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		live_function_add("ds_stack_create()", function(){
			var ds = ds_stack_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})
		
		live_function_add("audio_create_stream(filename)", function(filename){
			return audio_create_stream(filename)
		})
		
		// mod stuff
		live_function_add("set_mod_alarm(index, value)", function(index, value){
			return set_mod_alarm(index, value)
		})
		live_function_add("get_mod_alarm(index)", function(index){
			return get_mod_alarm(index)
		})
		
		live_function_add("instance_destroy([id, execute_event_flag])", function(a, b){
			return instance_destroy(a, b);
		});
		
		//live_function_add("riccyloader_apply_hooks()", function(){show_message("nice try...")})
		//live_function_add("riccyloader_get_hooks_list()", function(){show_message("nice try...")})
		//live_function_add("riccyloader_queue_hook_register(hook_name, func, signature)", function(a, b, c){show_message("nice try...")})
		//live_function_add("riccyloader_queue_hook_unregister(hook_name)", function(a){show_message("nice try...")})
		
		// polyfill
		live_variable_add("GM_is_sandboxed*", function(){
			return IS_SANDBOXXED
		})
		live_variable_add("RICCYLOADER_MOD_NAME*", function(){
			return RICCYLOADER_MOD_NAME
		})
	}
}
global.catspeak_function_replacement_list = []
function configure_catspeak_assets(){
	//trace(object_get_name(object_index))
	if object_index != obj_modloader{
		trace("WARNING: configure_catspeak_assets used out of scope!")
		return;
		exit;
	}else{
	    objects = []
		
		// asset_get_ids doesn't exist in old GM versions, oh well
		var __s = 0
		while object_exists(__s){
			array_push(objects, __s)
			__s++;
		}
		
		function add_catspeak_hook(name, func){
			array_push(global.catspeak_function_replacement_list, {"name": name, "func": func})
		}
		
		add_catspeak_hook("sprite_add", function(fname, imgnumb, removeback, smooth, xorig, yorig){
	        var sprite = sprite_add(fname, imgnumb, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != -4  && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    })

	    
	    add_catspeak_hook("sprite_add_ext", function(fname, imgnumb, xorig, yorig, prefetch){
	        var sprite = sprite_add_ext(fname, imgnumb, xorig, yorig, prefetch);
        
	        if (global.mod_index_processed != -4 && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    add_catspeak_hook("sprite_create_from_surface", function(id, x, y, w, h, removeback, smooth, xorig, yorig){
	        var sprite = sprite_create_from_surface(id, x, y, w, h, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != -4 && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    add_catspeak_hook("sprite_duplicate", function(ind){
	        var sprite = sprite_duplicate(ind);
        
	        if (global.mod_index_processed != -4)
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    add_catspeak_hook("sprite_replace", function(ind, fname, imgnumb, removeback, smooth, xorig, yorig){
	        var old = sprite_duplicate(ind);
	        sprite_replace(ind, fname, imgnumb, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != noone){
	            array_push(global.mods[global.mod_index_processed].sprites_to_free, {
	                sprite: ind,
	                old: old
	            });
	        }
	    });
		
	    add_catspeak_hook("sprite_assign", function(ind, source){
	        var old = sprite_duplicate(ind);
        
	        sprite_assign(ind, source);
        
	        if (global.mod_index_processed != noone){
	            array_push(global.mods[global.mod_index_processed].sprites_to_free, {
	                sprite: ind,
	                old: old
	            });
	        }
	    });
		
		/*
			live_function_add("surface_create(w, h)", function(w, h, format=surface_rgba8unorm){
				var surf = surface_create(w, h, format)
				
				if global.mod_index_processed != noone{
					__add_surface(surf)
				}
				return surf
			})
		*/
		
		add_catspeak_hook("surface_create", function(w, h){
			var surf = surface_create(w, h)
				
			if global.mod_index_processed != noone{
				__add_surface(surf)
			}
			return surf
		})


		add_catspeak_hook("surface_create_ext", function(name, w, h){
			var surf = surface_create_ext(name, w, h)
			if global.mod_index_processed != noone{
				__add_surface(surf)
			}
			return surf
		})
		
		add_catspeak_hook("buffer_create", function(size, type, alignment){
			var buff = buffer_create(size, type, alignment)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})		
		
		add_catspeak_hook("buffer_create_from_vertex_buffer", function(vertex_buffer, type, alignment){
			var buff = buffer_create_from_vertex_buffer(vertex_buffer, type, alignment)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})
		
		add_catspeak_hook("buffer_create_from_vertex_buffer_ext", function(vertex_buffer, type, alignment, start_vertex, num_vertices){
			var buff = buffer_create_from_vertex_buffer_ext(vertex_buffer, type, alignment, start_vertex, num_vertices)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})
		
		add_catspeak_hook("ds_grid_create", function(w, h){
			var ds = ds_grid_create(w, h)
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})
		add_catspeak_hook("ds_list_create", function(){
			var ds = ds_list_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		add_catspeak_hook("ds_map_create", function(){
			var ds = ds_map_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		add_catspeak_hook("ds_priority_create", function(){
			var ds = ds_priority_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		add_catspeak_hook("ds_queue_create", function(){
			var ds = ds_queue_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		add_catspeak_hook("ds_stack_create", function(){
			var ds = ds_stack_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})
		
		add_catspeak_hook("audio_create_stream", function(filename){
			return audio_create_stream(filename)
		})
		
		// mod stuff
		add_catspeak_hook("set_mod_alarm", function(index, value){
			return set_mod_alarm(index, value)
		})
		add_catspeak_hook("get_mod_alarm", function(index){
			return get_mod_alarm(index)
		})
		
		//add_catspeak_hook("riccyloader_apply_hooks()", function(){show_message("nice try...")})
		//add_catspeak_hook("riccyloader_get_hooks_list()", function(){show_message("nice try...")})
		//add_catspeak_hook("riccyloader_queue_hook_register(hook_name, func, signature)", function(a, b, c){show_message("nice try...")})
		//add_catspeak_hook("riccyloader_queue_hook_unregister(hook_name)", function(a){show_message("nice try...")})
		
		// polyfill
		Catspeak.interface.exposeConstant("GM_is_sandboxed", IS_SANDBOXXED)
		Catspeak.interface.exposeConstant("RICCYLOADER_MOD_NAME", RICCYLOADER_MOD_NAME)
		
		for (var i = 0; i < array_length(global.catspeak_function_replacement_list); i++){
			var name = global.catspeak_function_replacement_list[i].name
			var func = global.catspeak_function_replacement_list[i].func
			Catspeak.interface.exposeFunction(name, func);
		}
	}
}
#endregion

#region gmlive & catspeak checks
function check_for_avaiable_compilers(){
	var gmlive_exists = false;
	var catspeak_exists = false;
	
#region gmlive check
	var gmlive_obj = _RICCYLOADER_OBJ_GMLIVE
	
	var scr = asset_get_index("GMLive")
	if scr != 1 && script_exists(scr) && gmlive_obj != -1 && object_exists(gmlive_obj){
		//if instance_exists(obj_gmlive)
		gmlive_exists = true;
	}
#endregion

#region catspeak check
	var scr_catspeak_codegen_ind = asset_get_index("scr_catspeak_codegen")
	var scr_catspeak_lang_meow_lexer_ind = asset_get_index("scr_catspeak_lang_meow_lexer")
	if scr_catspeak_codegen_ind != -1 && scr_catspeak_lang_meow_lexer_ind != -1 && script_exists(scr_catspeak_codegen_ind) && script_exists(scr_catspeak_lang_meow_lexer_ind)
		catspeak_exists = true;
#endregion

	return [gmlive_exists, catspeak_exists]
}
#endregion
