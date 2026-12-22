package main

import "testing"

func TestUsableICEInterface(t *testing.T) {
	for name, want := range map[string]bool{
		"eth0": true, "enp1s0": true, "wlan0": true, "bond0": true, "br0": true, "br-lan": true,
		"docker0": false, "br-0123456789ab": false, "veth12ab34c": false, "virbr0": false, "incusbr0": false,
	} {
		if got := usableICEInterface(name); got != want {
			t.Errorf("usableICEInterface(%q) = %v, want %v", name, got, want)
		}
	}
}
