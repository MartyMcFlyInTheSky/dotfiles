__bash_command_entries() {
	bash_command 'clang conan build' 'conan build . -pr clang --build=missing -s build_type=Debug -c tools.build:skip_test=true'
	bash_command 'conan install' 'conan install . --build=missing'
	bash_command 'conan build ci' 'conan build . --build=missing -pr=ci'
	bash_command 'conan build debug w/ meteolib-tests' 'conan build . -pr meteolib --build=missing -s build_type=Debug -c tools.build:skip_test=false'
	bash_command 'conan build debug w/ tests' 'conan build . --build=missing -s build_type=Debug -c tools.build:skip_test=false'
	bash_command 'conan build debug' 'conan build . --build=missing -s build_type=Debug -c tools.build:skip_test=true'
	bash_command 'ctest debug all' 'ctest --preset conan-debug -j10'
	bash_command 'nmcli vpn up' 'nmcli connection up id meteomatics-vpn'
	bash_command 'nmcli vpn down' 'nmcli connection down id meteomatics-vpn'
	bash_command 'nmcli wired' "nmcli connection up 'Wired connection 1'"
	bash_command 'nmcli NahlasEmpire' 'nmcli connection up NahlasEmpire'
	bash_command 'format check' '~/dev/cpp-components/templates/clang_format_check/clang-format-check.sh'
	bash_command 'conf' 'conf status'
}
