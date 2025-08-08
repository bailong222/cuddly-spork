module coinflip::coin {
    use sui::object::{Self, UID};
    use sui::tx_context::TxContext;
    use sui::balance::{Self, Balance};
    use sui::transfer;
    use sui::event;
    use sui::hash::sha3_256;
    use sui::bls12381::bls12381_min_pk_verify;
    use sui::sui::SUI;

    use counter_nft::counter::Counter;
    use house_data::house::HouseData;

    struct GameCreatedEvent has copy, drop, store {
        player: address,
        game_id: UID,
        stake: u64,
    }

    struct GameResolvedEvent has copy, drop, store {
        player: address,
        game_id: UID,
        stake: u64,
        outcome: u8,
        won: bool,
        payout: u64,
    }

    struct Game has key {
        id: UID,
        player: address,
        stake: Balance<SUI>,
        vrf_input: vector<u8>,
        start_epoch: u64,
    }

    public entry fun start_game(
        counter: &mut Counter,
        coin: Balance<SUI>,
        house: &mut HouseData,
        ctx: &mut TxContext
    ): Game {
        let player = tx_context::sender(ctx);
        let stake = balance::value(&coin);
        let vrf_input = Counter::get_vrf_input_and_increment(counter, stake);
        let g = Game { id: object::new(ctx), player, stake: coin, vrf_input, start_epoch: tx_context::epoch(ctx) };
        event::emit(GameCreatedEvent { player, game_id: object::id(&g), stake });
        g
    }

    public entry fun finish_game(
        game: Game,
        sig: vector<u8>,
        house: &HouseData,
        ctx: &mut TxContext
    ) {
        let pk_ref = house.house_pubkey;
        let ok = bls12381_min_pk_verify(&pk_ref, &game.vrf_input, &sig);
        assert!(ok, 100);

        let mut data = vector::empty<u8>();
        vector::append(&mut data, sig);
}}