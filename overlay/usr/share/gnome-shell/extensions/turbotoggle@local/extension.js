import GObject from 'gi://GObject';
import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as QuickSettings from 'resource:///org/gnome/shell/ui/quickSettings.js';

const turboOn = () => {
    try {
        const [ok, bytes] = GLib.file_get_contents('/sys/devices/system/cpu/intel_pstate/no_turbo');
        return ok && new TextDecoder().decode(bytes).trim() === '0';
    } catch (e) { return false; }
};

const TurboToggle = GObject.registerClass(
class TurboToggle extends QuickSettings.QuickToggle {
    _init() {
        super._init({
            title: 'Turbo',
            iconName: 'power-profile-performance-symbolic',
            toggleMode: true,
        });
        this.checked = turboOn();
        this.connect('clicked', () => {
            try {
                const p = Gio.Subprocess.new(
                    ['sudo', '-n', '/usr/local/bin/turbotoggle', this.checked ? 'on' : 'off'],
                    Gio.SubprocessFlags.NONE);
                p.wait_async(null, () => { this.checked = turboOn(); });
            } catch (e) { logError(e); }
        });
    }
});

const TurboIndicator = GObject.registerClass(
class TurboIndicator extends QuickSettings.SystemIndicator {
    _init() {
        super._init();
        this.quickSettingsItems.push(new TurboToggle());
    }
    destroy() {
        this.quickSettingsItems.forEach(i => i.destroy());
        super.destroy();
    }
});

export default class TurboExtension extends Extension {
    enable() {
        this._indicator = new TurboIndicator();
        Main.panel.statusArea.quickSettings.addExternalIndicator(this._indicator);
    }
    disable() {
        this._indicator?.destroy();
        this._indicator = null;
    }
}
