module counter_nft::counter {
    use sui::object::{Self, UID};
    use sui::transfer;
    use sui::tx_context::TxContext;
    use sui::bcs;

    struct Counter has key {
        id: UID,
        count: u64,
    }

    public fun mint(ctx: &mut TxContext): Counter {
        Counter { id: object::new(ctx), count: 0 }
    }

    public entry fun transfer_to_sender(counter: Counter, ctx: &mut TxContext) {
        transfer::transfer(counter, tx_context::sender(ctx));
    }

    public fun get_vrf_input_and_increment(self: &mut Counter, extra: u64): vector<u8> {
        let mut vrf_input = object::id_bytes(self);
        let count_bytes = bcs::to_bytes(&self.count);
        let extra_bytes = bcs::to_bytes(&extra);
        vector::append(&mut vrf_input, count_bytes);
        vector::append(&mut vrf_input, extra_bytes);
        self.count = self.count + 1;
        vrf_input
    }
}