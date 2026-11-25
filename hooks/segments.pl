use strict;
use warnings;

my $cwd = shift // '';
local $/;
my $s = <STDIN> // '';
$s =~ s/\r//g;

sub unix {
    my $p = shift;
    $p =~ s{\\}{/}g;
    $p =~ s{^([A-Za-z]):(?=/|$)}{"/" . lc($1)}e;
    $p =~ s{^~(?=/|$)}{$ENV{HOME} // ''}e;
    $p;
}
sub resolve {
    my ($b, $p) = @_;
    $p = unix($p);
    $p =~ m{^/} ? $p : "$b/$p";
}

my $dir = $cwd eq '' ? '.' : unix($cwd);

$s =~ s/<<-?[ \t]*(['"]?)(\w+)\1([^\n]*)\n.*?\n[ \t]*\2[ \t]*(?=\n|$)/ $3/gs;
$s =~ s/<<-?[ \t]*(['"]?)(\w+)\1([^\n]*)\n.*\z/ $3/s;
$s =~ s/@'\n.*?\n'@/'HERESTRING'/gs;
$s =~ s/@"\n.*?\n"@/"HERESTRING"/gs;

my (@segs, @cur, $tok);
my $flush = sub { if (defined $tok) { push @cur, $tok; undef $tok } };
my $end = sub {
    my $sep = shift;
    $flush->();
    push @segs, [$sep, @cur] if @cur;
    @cur = ();
};
while (length $s) {
    if ($s =~ s/^[ \t]+//) { $flush->(); next }
    if ($s =~ s/^(&&|\|\||\$\(|[;|&\n()])//) { $end->($1 eq "\n" ? 'NL' : $1); next }
    if ($s =~ s/^'((?:[^']|'')*)'//) { $tok .= $1; next }
    if ($s =~ s/^"((?:\\.|`.|[^"\\`])*)"//s) { $tok .= $1; next }
    $s =~ s/^(.)//s;
    $tok .= $1;
}
$end->('END');

for my $seg (@segs) {
    my ($sep, @w) = @$seg;
    shift @w while @w && $w[0] =~ /^[A-Za-z_]\w*=/;
    next unless @w;
    my @out = map { my $t = $_; $t =~ s/[\t\n]/ /g; $t eq '' ? '""' : $t } @w;
    print join("\t", $dir, $sep, @out), "\n";
    if ($w[0] =~ /^(cd|Set-Location|sl|pushd|chdir)$/i) {
        my ($target) = grep { !/^-/ } @w[1 .. $#w];
        $dir = resolve($dir, $target) if defined $target;
    }
}
