# enforce-type

Independent pure-Python compiled validation for ordinary type annotations.
Python 3.14+, no runtime dependencies, no required model base class.

## Quickstart

```sh
python -m pip install enforce-type==0.2.0
```

```python
from dataclasses import dataclass
from enforce_type import compile_type

@dataclass
class User:
    name: str
    age: int
    active: bool = True

users = compile_type(User)
user = users.load({"name": "Ella", "age": 34})
assert users.check(user) is user
assert users.dump(user) == {"name": "Ella", "age": 34, "active": True}
assert users.load_partial({"active": False}) == {"active": False}
```

`check` validates native values without coercion. `load` constructs typed
values from decoded input, `dump` produces supported serialized values, and
`load_partial` validates supplied fields without constructing the root model.

See the [project guide](https://github.com/wispsy/enforce-type/blob/main/README.md)
for supported annotations, modes, constraints, and error handling.

[Source](https://github.com/wispsy/enforce-type) ·
[Issues](https://github.com/wispsy/enforce-type/issues) ·
[Changelog](https://github.com/wispsy/enforce-type/blob/main/CHANGELOG.md)
