import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import '../cubits/loan_cubit.dart';
import '../cubits/loan_state.dart';
import '../models/loan.dart';
import '../models/user.dart';
import '../widgets/book_card.dart';
import '../widgets/home_header.dart';
import '../widgets/info_view.dart';
import '../widgets/loan_card.dart';
import 'book_detail_page.dart';
import 'book_form_page.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tabIndex = 0; // 0 = Katalog Buku, 1 = Peminjaman
  bool _onlyMyLoans = true;

  void _openLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  void _openAddBook(BuildContext context) {
    final isLoggedIn = context.read<AuthCubit>().state.isLoggedIn;
    if (!isLoggedIn) {
      _openLogin(context);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BookFormPage()),
    );
  }

  void _showProfile(BuildContext context, User user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: 76,
                height: 76,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  gradient: AppColors.mainGradient,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                user.email,
                style: const TextStyle(color: AppColors.textGrey),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    context.read<AuthCubit>().logout();
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Logout'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmReturnLoan(BuildContext context, Loan loan) async {
    final title = loan.book?.judul ?? 'Buku #${loan.bookId}';
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(
          Icons.assignment_turned_in_rounded,
          color: AppColors.primary,
          size: 48,
        ),
        title: const Text('Kembalikan Buku?'),
        content: Text(
          'Tandai peminjaman "$title" sebagai Dikembalikan?',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Kembalikan'),
          ),
        ],
      ),
    );

    if (yakin != true || !context.mounted) return;
    await context.read<LoanCubit>().markReturned(loan);
  }

  Future<void> _confirmDeleteLoan(BuildContext context, Loan loan) async {
    final title = loan.book?.judul ?? 'Buku #${loan.bookId}';
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(
          Icons.delete_forever_rounded,
          color: AppColors.danger,
          size: 48,
        ),
        title: const Text('Hapus Peminjaman?'),
        content: Text(
          'Data peminjaman "$title" akan dihapus permanen.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true || !context.mounted) return;
    await context.read<LoanCubit>().deleteLoan(loan.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        return BlocBuilder<BookCubit, BookState>(
          builder: (context, bookState) {
            return BlocBuilder<LoanCubit, LoanState>(
              builder: (context, loanState) {
                final user = authState.user;
                final myLoanCount = loanState.loans
                    .where((l) => user != null && l.userId == user.id)
                    .length;

                return Scaffold(
                  floatingActionButton: _tabIndex == 0 && authState.isLoggedIn
                      ? FloatingActionButton.extended(
                          onPressed: () => _openAddBook(context),
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Tambah Buku'),
                        )
                      : null,
                  bottomNavigationBar: NavigationBar(
                    selectedIndex: _tabIndex,
                    onDestinationSelected: (index) {
                      setState(() => _tabIndex = index);
                      if (index == 1 && authState.isLoggedIn) {
                        context.read<LoanCubit>().loadLoans();
                      }
                    },
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.menu_book_outlined),
                        selectedIcon: Icon(Icons.menu_book_rounded),
                        label: 'Katalog Buku',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.assignment_outlined),
                        selectedIcon: Icon(Icons.assignment_rounded),
                        label: 'Peminjaman',
                      ),
                    ],
                  ),
                  body: Column(
                    children: [
                      HomeHeader(
                        user: user,
                        isChecking: authState.isChecking,
                        totalBooks: bookState.books.length,
                        myLoans: myLoanCount,
                        onLoginTap: () => _openLogin(context),
                        onProfileTap: () => _showProfile(context, user!),
                      ),
                      Expanded(
                        child: _tabIndex == 0
                            ? _buildBookTab(context, bookState)
                            : _buildLoanTab(context, loanState, user),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildBookTab(BuildContext context, BookState state) {
    final bookCubit = context.read<BookCubit>();

    if (state.isLoading && state.books.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorText != null && state.books.isEmpty) {
      return InfoView(
        icon: Icons.cloud_off_rounded,
        title: 'Oops, gagal terhubung',
        subtitle: state.errorText!,
        buttonText: 'Coba Lagi',
        onPressed: bookCubit.loadBooks,
      );
    }

    if (state.books.isEmpty) {
      return RefreshIndicator(
        onRefresh: bookCubit.loadBooks,
        child: ListView(
          children: const [
            SizedBox(height: 40),
            InfoView(
              icon: Icons.menu_book_outlined,
              title: 'Belum ada buku di katalog',
              subtitle: 'Login sebagai anggota untuk menambahkan koleksi buku.',
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: bookCubit.loadBooks,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        itemCount: state.books.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 14),
              child: Text(
                'Katalog Koleksi Buku 📚',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            );
          }

          final book = state.books[index - 1];
          return BookCard(
            book: book,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BookDetailPage(book: book)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoanTab(BuildContext context, LoanState state, User? user) {
    if (user == null) {
      return InfoView(
        icon: Icons.lock_outline_rounded,
        title: 'Login Diperlukan',
        subtitle:
            'Masuk terlebih dahulu untuk melihat daftar peminjaman dan meminjam koleksi buku SiPustaka.',
        buttonText: 'Login Sekarang',
        buttonIcon: Icons.login_rounded,
        onPressed: () => _openLogin(context),
      );
    }

    final loanCubit = context.read<LoanCubit>();

    if (state.isLoading && state.loans.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorText != null && state.loans.isEmpty) {
      return InfoView(
        icon: Icons.cloud_off_rounded,
        title: 'Gagal memuat peminjaman',
        subtitle: state.errorText!,
        buttonText: 'Coba Lagi',
        onPressed: loanCubit.loadLoans,
      );
    }

    final filteredLoans = _onlyMyLoans
        ? state.loans.where((l) => l.userId == user.id).toList()
        : state.loans;

    return RefreshIndicator(
      onRefresh: loanCubit.loadLoans,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 90),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Milik Saya'),
                selected: _onlyMyLoans,
                onSelected: (_) => setState(() => _onlyMyLoans = true),
              ),
              ChoiceChip(
                label: const Text('Semua Peminjaman'),
                selected: !_onlyMyLoans,
                onSelected: (_) => setState(() => _onlyMyLoans = false),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (filteredLoans.isEmpty)
            InfoView(
              icon: Icons.assignment_outlined,
              title: 'Belum ada transaksi peminjaman',
              subtitle: _onlyMyLoans
                  ? 'Pilih buku pada tab Katalog Buku untuk mengajukan peminjaman.'
                  : 'Belum ada data peminjaman yang tercatat di server.',
            )
          else
            ...filteredLoans.map(
              (loan) => LoanCard(
                loan: loan,
                isMine: loan.userId == user.id,
                isBusy: state.isSaving,
                onMarkReturned: () => _confirmReturnLoan(context, loan),
                onDelete: () => _confirmDeleteLoan(context, loan),
              ),
            ),
        ],
      ),
    );
  }
}
