use strict;
use warnings;

use Test::More;

use Text::MultiMarkdown7::XS qw(multimarkdown7);

subtest 'basic HTML' => sub {
	my $html = multimarkdown7( qq{# Title\n\nSome *emph* and "quotes".\n} );
	like( $html, qr{<h1 id="title">Title</h1>}, 'heading with an id' );
	like( $html, qr{<em>emph</em>}, 'emphasis' );
	like( $html, qr{&#8220;quotes&#8221;}, 'English smart quotes by default' );
	unlike( $html, qr{<html}, 'a snippet without metadata' );
	};

subtest 'Unicode' => sub {
	my $text = "caf\x{e9} \x{2603}";
	my $html = multimarkdown7( $text );
	like( $html, qr/\Q$text\E/, 'non-ASCII characters come back as characters' );
	ok( utf8::is_utf8( $html ), 'the result is a character string' );
	};

subtest 'footnotes' => sub {
	my $text = "Text.[^1]\n\n[^1]: A note.\n";
	like( multimarkdown7( $text ), qr/class="footnote"/, 'footnotes by default' );
	unlike( multimarkdown7( $text, { compatibility => 1 } ), qr/class="footnote"/,
		'no footnotes in compatibility mode' );
	};

subtest 'document' => sub {
	my $plain    = "Hello\n";
	my $metadata = "Title: Doc\n\nHello\n";
	like( multimarkdown7( $plain, { document => 'complete' } ), qr/\A<!DOCTYPE html>/,
		'complete forces a full document' );
	like( multimarkdown7( $metadata ), qr/<html/,
		'auto makes a full document when there is metadata' );
	unlike( multimarkdown7( $metadata, { document => 'snippet' } ), qr/<html/,
		'snippet forces a fragment even with metadata' );
	};

subtest 'quotes' => sub {
	like( multimarkdown7( q{"hi"}, { quotes => 'french' } ), qr/&#171;hi&#187;/,
		'French guillemets' );
	};

subtest 'critic' => sub {
	my $text = 'a {++b++} c';
	like( multimarkdown7( $text, { critic => 'accept' } ), qr{<p>a b c</p>},
		'accept takes the insertion' );
	is( multimarkdown7( $text, { format => 'mmd', critic => 'reject' } ), 'a  c',
		'reject drops the insertion' );
	};

subtest 'mmd format' => sub {
	my $text = "# Title\n\nSome *emph*.\n";
	is( multimarkdown7( $text, { format => 'mmd' } ), $text,
		'mmd returns the source unchanged' );
	};

subtest 'empty input' => sub {
	my $html = multimarkdown7( '' );
	ok( defined $html, 'empty text converts to a defined value' );
	};

done_testing();
