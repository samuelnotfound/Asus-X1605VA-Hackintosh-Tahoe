// SPDX-License-Identifier: BSD-3-Clause
#include "AsusLidProtocol.hpp"
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <iterator>
#include <vector>

int main(int argc, char **argv) {
    using AsusLid::State;
    std::array<uint8_t,16> mailbox;
    for (size_t i = 0; i < mailbox.size(); ++i) mailbox[i] = uint8_t(i + 50);
    const auto original = mailbox;
    for (const auto expected : {State::Closed, State::Open}) {
        unsigned calls = 0;
        const auto result = AsusLid::query(mailbox.data(), [&] {
            ++calls;
            assert(mailbox[0] == 0x30 && mailbox[1] == 0);
            assert(mailbox[2] == 1 && mailbox[3] == 0);
            assert(mailbox[4] == 16 && mailbox[5] == 0);
            assert(mailbox[6] == original[6]); // preserve STAS
            assert(mailbox[7] == 0xff && mailbox[8] == 0xff);
            assert(mailbox[9] == 0xe0 && mailbox[10] == 1);
            mailbox[7] = 0;
            mailbox[9] = expected == State::Open ? 1 : 0;
            return true;
        });
        assert(result == expected && calls == 1 && mailbox == original);
    }
    for (const uint8_t bad : {2, 0x7f, 0xfe, 0xff}) {
        assert(AsusLid::query(mailbox.data(), [&] {
            mailbox[7] = 0; mailbox[9] = bad; return true;
        }) == State::Unknown);
        assert(mailbox == original);
    }
    unsigned attempts = 0;
    assert(AsusLid::query(mailbox.data(), [&] { ++attempts; return true; }) == State::Unknown);
    assert(attempts == 5 && mailbox == original);
    assert(AsusLid::query(mailbox.data(), [] { return false; }) == State::Unknown);
    assert(mailbox == original);
    assert(AsusLid::query(nullptr, [] { assert(false); return true; }) == State::Unknown);

    // Actual position, not event parity: duplicate close events are safe, and
    // the first open event wakes even after several closes. Unknown fails open.
    for (unsigned i = 0; i < 3; ++i) assert(AsusLid::suppress(0x80, State::Closed, false));
    assert(!AsusLid::suppress(0x80, State::Open, false));
    assert(!AsusLid::suppress(0x80, State::Unknown, false));
    assert(!AsusLid::suppress(0x80, State::Closed, true));
    for (unsigned event = 0; event < 256; ++event)
        if (event != 0x80) assert(!AsusLid::suppress(uint8_t(event), State::Closed, false));

    std::vector<uint8_t> fixture(620086,0);
    std::memcpy(fixture.data(), "DSDT", 4);
    for (unsigned i = 0; i < 4; ++i) fixture[4+i] = uint8_t(fixture.size() >> (8*i));
    std::memcpy(fixture.data()+10,"_ASUS_Notebook",14);
    struct Signature { const uint8_t *p; size_t n; };
    const Signature signatures[] = {
        {AsusLid::LidEvent,sizeof(AsusLid::LidEvent)}, {AsusLid::ReadPin,sizeof(AsusLid::ReadPin)},
        {AsusLid::MailboxCall,sizeof(AsusLid::MailboxCall)}, {AsusLid::TriggerSmi,sizeof(AsusLid::TriggerSmi)},
        {AsusLid::SmiRegion,sizeof(AsusLid::SmiRegion)}, {AsusLid::MailboxRegion,sizeof(AsusLid::MailboxRegion)},
        {AsusLid::MailboxFields,sizeof(AsusLid::MailboxFields)}
    };
    size_t cursor = 64;
    for (auto s : signatures) { std::copy(s.p,s.p+s.n,fixture.begin()+cursor); cursor += s.n+16; }
    assert(AsusLid::matches(fixture.data(),fixture.size()));
    cursor = 64;
    for (auto s : signatures) {
        fixture[cursor] ^= 1;
        assert(!AsusLid::matches(fixture.data(),fixture.size()));
        fixture[cursor] ^= 1; cursor += s.n+16;
    }
    fixture[10] = 'X'; assert(!AsusLid::matches(fixture.data(),fixture.size())); fixture[10] = '_';
    fixture[4] ^= 1; assert(!AsusLid::matches(fixture.data(),fixture.size())); fixture[4] ^= 1;
    assert(!AsusLid::matches(fixture.data(),36));
    assert(!AsusLid::matches(nullptr,620086));
    if (argc == 2) {
        std::ifstream stream(argv[1],std::ios::binary);
        const std::vector<uint8_t> firmware((std::istreambuf_iterator<char>(stream)),{});
        assert(AsusLid::matches(firmware.data(),firmware.size()));
        puts("PASS: local firmware matches; no query or hardware access performed.");
    }
    puts("PASS: native read request, exact mailbox restoration, retries, sentinels, duplicate closes, open/unknown wake, probe mode and firmware isolation.");
}
