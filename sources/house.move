module house_data::house {
    use sui::object::{Self, UID};
    use sui::tx_context::TxContext;

    struct HouseData has key {
        id: UID,
        house_pubkey: vector<u8>,
        fee_bp: u16,
    }

    public fun init(pubkey: vector<u8>, fee_bp: u16, ctx: &mut TxContext): HouseData {
        HouseData { id: object::new(ctx), house_pubkey: pubkey, fee_bp }
    }

    public entry fun set_pubkey(h: &mut HouseData, new_pubkey: vector<u8>) {
        h.house_pubkey = new_pubkey;
    }

    public fun house_pubkey(h: &HouseData): &vector<u8> { &h.house_pubkey }
    public fun base_fee_in_bp(h: &HouseData): u16 { h.fee_bp }
}