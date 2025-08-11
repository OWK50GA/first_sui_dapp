module sui_eth::sui_eth;

use sui::event;
use sui::clock::Clock;

public struct Person has store, key {
    id: UID,
    name: std::string::String,
    age: u8,
    marital_status: bool
}

public struct PersonCreated has copy, drop {
    name: std::string::String, // Name of the person that got added
    age: u8,
    timestamp: u64 //Time they got added
}

public struct PersonDeleted has copy, drop {
    name: std::string::String, // Name of the person that got deleted
    timestamp: u64 //Time they got deleted
}

public struct MaritalStatusUpdated has copy, drop {
    person: std::string::String, // Name of the person that got their marital status updated
    new_marital_status: bool,
    timestamp: u64 //Time they had their marital status updated
}

entry fun create_person(name: std::string::String, age: u8, ctx: &mut TxContext) {
    let new_person = Person {
        id: object::new(ctx),
        name,
        age,
        marital_status: false
    };

    transfer::public_transfer(new_person, ctx.sender());

    event::emit( PersonCreated {
        name,
        age,
        timestamp: ctx.epoch_timestamp_ms()
    } );
}

entry fun read_person(person: &Person): std::string::String {
    person.name
}

entry fun update_marital_status(person: &mut Person, clock: &Clock) {
    person.marital_status = !person.marital_status;

    event::emit( MaritalStatusUpdated {
        person: person.name,
        new_marital_status: person.marital_status,
        timestamp: clock.timestamp_ms()
    });
}

entry fun delete_person(person: Person, clock: &Clock) {
    let Person { id, name, age: _age, marital_status: _marital_status } = person;
    object::delete(id);

    event::emit( PersonDeleted {
        name,
        timestamp: clock.timestamp_ms()
    } );
}