program cashier;
uses crt, fgl, sysutils, math;

type
product_pt = ^product_t;
product_t = record
	name: string;
	price: real;
end;

type list_product_t = record
	product_type: string;
	data: array of product_t;
end;

const LIST_PRODUCT: array of list_product_t = (
	(
		product_type: 'food';
		data: (
			(
				name: 'Mie Bangladesh';
				price: 1000;
			),
			(
				name: 'Martabak';
				price: 2000;
			),
			(
				name: 'Burger';
				price: 3000;
			),
			(
				name: 'Roti Bakar';
				price: 4000;
			),
			(
				name: 'Sate Padang';
				price: 5000;
			)
		);
	),
	(
		product_type: 'drinks';
		data: (
			(
				name: 'Jus Jeruk';
				price: 6000;
			),
			(
				name: 'Jus Mangga';
				price: 7000;
			),
			(
				name: 'Jus Alpukat';
				price: 8000;
			),
			(
				name: 'Susu Coklat';
				price: 9000;
			),
			(
				name: 'Susu Stroberi';
				price: 10000;
			)
		);
	)
);

var list_product_grouped: array of product_pt = ();

procedure print_daftar_product(); inline;
var
	i, j: integer;
	product_type: string;
	list_product_: list_product_t;
	product: product_t;
	data: array of product_t;
begin
	for i := 0 to Length(LIST_PRODUCT) - 1 do
	begin
		list_product_ := LIST_PRODUCT[i];
		data := list_product_.data;
		product_type := list_product_.product_type;

		writeln(format('==== LIST OF %s ====', [uppercase(product_type)]));

		for j := 0 to Length(list_product_.data) - 1 do
		begin
			product := data[j];

			writeln(format('%d %s ($%f)', [j + 1 + (5 * i), product.name, product.price]));
		end;

		writeln('==================================');
	end;
end;

type
	cart_item_pt = ^cart_item_t;
	cart_item_t = record
		product: product_pt;
		count: integer;
	end;

var
	data: array of product_t;
	index, jndex: integer;
	kode: integer;
	cart: specialize TFPGList<cart_item_pt>;
	cart_item: cart_item_pt;
	confirmation_code: char;
	discount, total: real;

label confirmation;

begin
	clrscr;

	for index := 0 to (Length(LIST_PRODUCT) - 1) do
	begin
		data := LIST_PRODUCT[index].data;

		for jndex := 0 to (Length(data) - 1) do
		begin
			insert(@data[jndex], list_product_grouped, Length(list_product_grouped) + 1);
		end;
	end;

	cart := specialize TFPGList<cart_item_pt>.create;

	repeat
		clrscr;
		print_daftar_product;

		write('Please type the code of the product you wish to order (0 to stop): ');
		readln(kode);

		if (kode = 0) then
			goto confirmation;

		new(cart_item);

		cart_item^.product := list_product_grouped[kode - 1];

		write(format('How many of %s do you wish to order? ', [cart_item^.product^.name]));
		readln(cart_item^.count);

		if (cart_item^.count = 0) then
			continue;

		cart.insert(cart.count, cart_item);

		writeln(format('Order successfully placed. Subtotal: $%f', [cart_item^.product^.price * cart_item^.count]));
		writeln('[PRESS ANYTHING TO CONFIRM]');
		readln();
		continue;

confirmation:
		clrscr;

		writeln('YOUR ORDERS');
		writeln('====================================');
		for index := 0 to cart.count - 1 do
		begin
			writeln(format('%d. %s %d ($%f)', [index + 1, cart[index]^.product^.name, cart[index]^.count, cart[index]^.product^.price]));
		end;
		writeln('====================================');
		write('Continue? (Y/n) ');
		readln(confirmation_code);

		confirmation_code := lowercase(confirmation_code);

		if ((confirmation_code = 'y') or (confirmation_code = #13)) then
		begin
			clrscr;

			total := 0;

			for cart_item in cart do
			begin
				total := total + cart_item^.product^.price * cart_item^.count;
			end;

			if total > 100000 then
				discount := total * 0.1;

			writeln(format('Price before discount : $%f', [total]));
			writeln(format('Discount              : $%f', [discount]));
			writeln(format('Price after discount  : $%f', [total - discount]));
			break;
		end
		else
		begin
			write('Apakah Anda ingin reset keranjangnya? (y/N) ');
			readln(confirmation_code);

			confirmation_code := lowercase(confirmation_code);

			if ((confirmation_code = 'y')) then
			begin
				cart.clear;
			end;
			continue;
		end;
	until false;
end.
